#!/usr/bin/env python3
"""Pulses the motherboard RGB to the beat of whatever is playing (YouTube, music...).

While a media player reports "Playing" (playerctl), the output it plays to is recorded,
its bass is picked out and each beat flashes the LEDs from a dim wing plum up to
plumage green, the colours of openrgb/rog-mech.sh. Paused or stopped, the lights go
back to steady green and nothing is recorded.

    rgb-beat.py          run (started by hyprland.lua)
    rgb-beat.py --test   pulse at 120 bpm for 5 seconds, without any audio
    rgb-beat.py --list   show the outputs and which one would be listened to
    rgb-beat.py --output "Built-in"   always listen to this output (part of its name
                         is enough) instead of following the app; see OUTPUT below

Colours go to an OpenRGB server, because starting `openrgb` once per colour is far too
slow. One is started here, on localhost only, unless one is already running.
"""
import argparse, array, fcntl, json, math, os, select, signal, socket, struct, subprocess, sys, threading, time

REST = (0x48, 0x08, 0x1E)   # between beats: dim plum (never black, so it doesn't strobe)
BEAT = (0x30, 0xFF, 0x40)   # on the beat, and the steady colour when nothing plays
FADE = 0.22                 # seconds for a flash to fade to about a third
MIN_GAP = 0.28              # shortest time between flashes
SENSITIVITY = 1.15          # how far above the average bass a beat is; lower = more flashes
OUTPUT = ""                 # always listen to this output, e.g. "Built-in"; empty follows the app
DEVICE = "ASUS ROG STRIX Z390-F"

RATE, BLOCK = 4000, 80      # 4 kHz mono in 20 ms blocks is plenty for bass
FRAME = 1 / 30
ADDRESS = ("127.0.0.1", 6742)


class Beats:
    """Turns blocks of 16-bit samples into a pulse level from 0 to 1."""

    def __init__(self):
        self.a = 1 - math.exp(-2 * math.pi * 130 / RATE)  # low-pass at 130 Hz
        self.lp1 = self.lp2 = self.average = self.previous = self.pulse = 0.0
        self.since = 1.0
        self.count = 0

    def feed(self, samples):
        total = everything = 0.0
        for s in samples:
            self.lp1 += self.a * (s - self.lp1)
            self.lp2 += self.a * (self.lp1 - self.lp2)
            total += self.lp2 * self.lp2
            everything += s * s
        level = math.sqrt(total / len(samples))
        bassy = level > 0.2 * math.sqrt(everything / len(samples))  # ignores hiss and speech
        step = len(samples) / RATE
        self.since += step
        self.pulse *= math.exp(-step / FADE)
        if (bassy and level > 40 and level > self.average * SENSITIVITY
                and level > self.previous and self.since >= MIN_GAP):
            self.pulse, self.since = 1.0, 0.0
            self.count += 1
        self.average += (level - self.average) * step / 0.8
        self.previous = level
        return self.pulse


class Lights:
    """The few OpenRGB SDK messages needed to drive one device in Direct mode."""

    def __init__(self):
        self.sock = socket.create_connection(ADDRESS, timeout=5)
        self.send(0, 50, b"rgb-beat\0")
        for self.device in range(struct.unpack("<I", self.ask(0, 0))[0]):
            name, self.leds, self.mode = self.describe(self.ask(self.device, 1, struct.pack("<I", 0)))
            if name.startswith(DEVICE):
                return
        raise RuntimeError(f"OpenRGB has no device called {DEVICE}")

    def send(self, device, packet, data=b""):
        self.sock.sendall(struct.pack("<4sIII", b"ORGB", device, packet, len(data)) + data)

    def receive(self, size):
        data = b""
        while len(data) < size:
            part = self.sock.recv(size - len(data))
            if not part:
                raise ConnectionError("OpenRGB server closed the connection")
            data += part
        return data

    def ask(self, device, packet, data=b""):
        self.send(device, packet, data)
        while True:  # skip anything else the server announces, e.g. a device list update
            _, _, got, size = struct.unpack("<4sIII", self.receive(16))
            body = self.receive(size)
            if got == packet:
                return body

    @staticmethod
    def describe(data):
        """Name, LED count and Direct mode from a (protocol 0) controller description."""
        at = 8  # past the size and device type

        def number(fmt):
            nonlocal at
            value = struct.unpack_from("<" + fmt, data, at)[0]
            at += struct.calcsize("<" + fmt)
            return value

        def text():
            nonlocal at
            size = number("H")
            at += size
            return data[at - size:at].rstrip(b"\0").decode(errors="replace")

        name = [text() for _ in range(5)][0]
        modes = number("H")
        at += 4  # active mode
        direct = None
        for index in range(modes):
            start = at
            title = text()
            at += 9 * 4
            colours = number("H")
            at += colours * 4
            if title == "Direct":
                direct = struct.pack("<i", index) + data[start:at]
        for _ in range(number("H")):  # zones
            text()
            at += 4 * 4
            matrix = number("H")
            at += matrix
        return name, number("H"), direct

    def direct(self):
        """Switch the board to Direct mode, the only one that shows live colours."""
        if self.mode is None:
            raise RuntimeError(f"{DEVICE} has no Direct mode")
        # message 1100 ("custom mode") isn't enough: it only changes the mode inside
        # OpenRGB, and the board carries on showing its static colour
        self.send(self.device, 1101, struct.pack("<I", len(self.mode) + 4) + self.mode)

    def show(self, colour):
        colours = struct.pack("<H", self.leds) + bytes((*colour, 0)) * self.leds
        self.send(self.device, 1050, struct.pack("<I", len(colours) + 4) + colours)
        # the server can announce changes; drop them so its buffer never fills up
        while select.select([self.sock], [], [], 0)[0]:
            if not self.sock.recv(4096):
                raise ConnectionError("OpenRGB server closed the connection")


def mix(pulse):
    return tuple(round(r + (b - r) * pulse) for r, b in zip(REST, BEAT))


def output(*command):
    try:
        return subprocess.run(command, capture_output=True, text=True, timeout=5).stdout
    except (OSError, subprocess.TimeoutExpired):
        return ""


def sinks():
    """(number, name, description) of every output."""
    try:
        return [(s["index"], s["name"], s["description"]) for s in json.loads(output("pactl", "-f", "json", "list", "sinks"))]
    except ValueError:
        return []


def playing_sink():
    """The output the playing app's sound goes to, or None when nothing is playing.

    Apps can be sent to an output other than the default one, so this looks at the
    player's own audio stream first, then any other active stream, then the default.
    """
    lines = output("playerctl", "-a", "status", "-f", "{{playerName}} {{status}}").splitlines()
    players = [line.rsplit(" ", 1)[0].lower() for line in lines if line.endswith(" Playing")]
    if not players:
        return None
    if OUTPUT:
        for _, name, description in sinks():
            if OUTPUT.lower() in f"{description} {name}".lower():
                return name
        return None  # e.g. an unplugged headset
    try:
        streams = json.loads(output("pactl", "-f", "json", "list", "sink-inputs"))
    except ValueError:
        streams = []
    streams = [s for s in streams if not s.get("corked")]

    def from_player(stream):
        about = stream.get("properties", {})
        names = f"{about.get('application.name', '')} {about.get('application.process.binary', '')}".lower()
        return any(player in names for player in players)

    streams.sort(key=from_player, reverse=True)
    if streams:
        for number, name, _ in sinks():
            if number == streams[0]["sink"]:
                return name
    return output("pactl", "get-default-sink").strip() or None


def follow(lights, sink):
    """Pulse along with this output until playback stops or moves to another output."""
    recorder = subprocess.Popen(
        ["parec", f"--device={sink}.monitor", "--format=s16le", f"--rate={RATE}", "--channels=1",
         "--latency-msec=20", "--client-name=rgb-beat"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL)
    done = threading.Event()

    def watch():
        while not done.wait(1):
            if playing_sink() != sink:
                done.set()

    threading.Thread(target=watch, daemon=True).start()
    beats, shown, last, pending = Beats(), None, 0.0, b""
    try:
        lights.direct()
        while not done.is_set():
            if not select.select([recorder.stdout], [], [], 0.2)[0]:
                continue
            data = os.read(recorder.stdout.fileno(), 65536)
            if not data:
                time.sleep(1)  # the recorder stopped, e.g. the audio server is restarting
                return
            pending += data
            while len(pending) >= BLOCK * 2:
                beats.feed(array.array("h", pending[:BLOCK * 2]))
                pending = pending[BLOCK * 2:]
            colour, now = mix(beats.pulse), time.monotonic()
            if colour != shown and now - last >= FRAME:
                lights.show(colour)
                shown, last = colour, now
    finally:
        done.set()
        recorder.terminate()
        recorder.wait()


def connect():
    """Connect to the OpenRGB server, starting one if needed. Returns it if started."""
    try:
        return Lights(), None
    except OSError:
        pass
    # --server-host matters: by default OpenRGB listens on every network interface
    server = subprocess.Popen(
        ["openrgb", "--noautoconnect", "--server", "--server-host", ADDRESS[0], "-p", "rog-mech"],
        stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    for _ in range(60):
        time.sleep(0.5)
        try:
            return Lights(), server
        except (OSError, RuntimeError):  # not listening yet, or still detecting devices
            if server.poll() is not None:
                break
    server.terminate()
    sys.exit("rgb-beat: couldn't reach an OpenRGB server")


def only_copy():
    """Two copies would fight over the lights. Waits a little for an old one to finish."""
    lock = open(os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "rgb-beat.lock"), "w")
    for _ in range(10):
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
            return lock
        except OSError:
            time.sleep(0.5)
    sys.exit("rgb-beat: already running (stop it with: pkill -f rgb-beat.py)")


def stop(server):
    if server:
        server.terminate()
        server.wait()


def main():
    global OUTPUT
    parser = argparse.ArgumentParser(description="Pulses the RGB to the beat of whatever is playing.")
    parser.add_argument("--output", default=OUTPUT, help="always listen to this output (part of its name)")
    parser.add_argument("--list", action="store_true", help="show the outputs and exit")
    parser.add_argument("--test", action="store_true", help="flash for 5 seconds without audio")
    options = parser.parse_args()
    OUTPUT = options.output
    if OUTPUT and not any(OUTPUT.lower() in f"{d} {n}".lower() for _, n, d in sinks()):
        print(f"rgb-beat: no output matches {OUTPUT!r} right now, see --list", file=sys.stderr)
    if options.list:
        current = playing_sink()
        for _, name, description in sinks():
            print("*" if name == current else " ", description)
        print("(* = listening to this one)" if current else "(nothing is playing)")
        return

    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    lock = only_copy()  # held until the script ends
    lights, server = connect()
    try:
        if options.test:
            lights.direct()
            start = time.monotonic()
            while (t := time.monotonic() - start) < 5:
                lights.show(mix(math.exp(-(t % 0.5) / FADE)))
                time.sleep(FRAME)
            return
        while True:
            try:
                sink = playing_sink()
                if sink:
                    follow(lights, sink)
                    lights.show(BEAT)
            except OSError:  # the OpenRGB server went away
                stop(server)
                server = None
                time.sleep(1)
                lights, server = connect()
            time.sleep(1)
    except KeyboardInterrupt:
        pass
    finally:
        try:
            lights.show(BEAT)
            time.sleep(0.2)
        except OSError:
            pass
        stop(server)


if __name__ == "__main__":
    main()

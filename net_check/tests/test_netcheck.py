import importlib.util
import unittest
from importlib.machinery import SourceFileLoader
from pathlib import Path

loader = SourceFileLoader("netcheck", str(Path(__file__).resolve().parent.parent / "netcheck"))
spec = importlib.util.spec_from_loader("netcheck", loader)
nc = importlib.util.module_from_spec(spec)
loader.exec_module(nc)

REPLY = " method return sender=:1.5 -> dest=:1.9 reply_serial=2\n"


def props(available, kind, speed, signal, flag="true"):
    """As the factory service answers: one flat structure, although its description says four pairs."""
    return (REPLY + f"""    struct {{
       int32 {available}
       boolean {flag}
       int32 {kind}
       boolean {flag}
       double {speed}
       boolean {flag}
       uint32 {signal}
       boolean {flag}
    }}
""")


def service(kind, name, state, interface, path):
    return f"""       struct {{
          object path "/net/connman/service/{path}"
          array [
             dict entry(
                string "Type"
                variant                   string "{kind}"
             )
             dict entry(
                string "State"
                variant                   string "{state}"
             )
             dict entry(
                string "Name"
                variant                   string "{name}"
             )
             dict entry(
                string "Strength"
                variant                   byte 72
             )
             dict entry(
                string "Favorite"
                variant                   boolean true
             )
             dict entry(
                string "Ethernet"
                variant                   array [
                      dict entry(
                         string "Interface"
                         variant                            string "{interface}"
                      )
                      dict entry(
                         string "Address"
                         variant                            string "02:00:5E:44:55:66"
                      )
                   ]
             )
          ]
       }}
"""


def reading(box="", services="", firmware="NAC_SOC_SYS_44.07.33.32_NAC", end="## end\n", route="usb0"):
    return f"""## system
 firmware {firmware}
 uptime 900.10
 load 1.20
## box_traces
 interface usb0
 usb 0201
 mqtt 1
## interfaces
 lo other unknown 1 10 10
 usb0 other up 1 1000 2000
 wlan0 wifi up 1 5000000 2000
 mlan02005e445566 other down - - -
## addresses
 2: usb0: <UP> mtu 1500
     link/ether 02:00:5e:11:22:33 brd ff:ff:ff:ff:ff:ff
     inet 192.168.193.2/24 scope global usb0
     inet6 fe80::5eff:fe11:2233/64 scope link
 3: wlan0: <UP> mtu 1500
     inet 8.8.4.4/24 scope global wlan0
     inet6 2a01:e0a:1:2:0:5eff:fe44:5566/64 scope global
 read ok
## routes
 default via 192.168.193.1 dev {route} metric 5
 read ok
## rules
 0: from all lookup local
 read ok
## dns
 192.168.193.1
 8.8.8.8
 read ok
## wireless
 Inter-| sta-|   Quality
  wlan0: 0000   50.  -61.  -256        0
## box_service
 :1.5
{box}## connman_service
 :1.7
## connman.services
{REPLY}{services}{end}"""


def box(presence, connection, p):
    return "".join(f"## box.{k}\n{REPLY}    int32 {v}\n" for k, v in (
        ("getPresenceStatus", presence), ("getATBType", 2), ("getConnectionStatus", connection), ("getBusyStatus", 1))) \
        + "## box.getConnectionProperties\n" + p


WIFI = service("wifi", "SECRETSSID\n\x1b[31mX", "online", "wlan0", "wifi_02005e445566_5345_managed_psk")


def text(*a, **k):
    return nc.report(nc.understand(nc.sections(reading(*a, **k))))


class Reading(unittest.TestCase):
    def test_connected(self):
        t = text(box(1, 1, props(1, 4, 7200, 63)), WIFI)
        self.assertIn("Telematics box: present, mobile data channel open, type: HSPA (3G)", t)
        self.assertIn("Wi-Fi: connected on wlan0, signal 72 out of 100, internet checked by the NAC", t)
        self.assertIn("Way out to the internet: usb0 (telematics box)", t)
        self.assertIn("signal -61 dBm", t)
        self.assertNotIn("  !", t)

    def test_other_states(self):
        never = props(0, 1, 0, 0, "false")
        self.assertIn("no mobile data channel open now, network type: EDGE (2G)", text(box(1, 6, props(0, 2, 0, 20))))
        self.assertIn("said nothing about its mobile network yet", text(box(1, 6, never)))
        self.assertNotIn("GPRS", text(box(1, 6, never)))
        self.assertIn("could not be read", text(box(1, 6, REPLY)))
        self.assertIn("service says it is absent", text(box(0, 6, never)))
        self.assertIn("4G, for instance", text(box(1, 1, props(1, 0, 0, 0))))
        self.assertIn("type 9 = unknown", text(box(1, 1, props(1, 9, 0, 0))))

    def test_nested_or_unexpected_properties(self):
        nested = REPLY + "".join(f"    struct {{\n       {v}\n" for v in ("uint32 1", "boolean true", "uint32 2", "boolean true", "double 236.5",
                                                     "boolean true", "uint32 9", "boolean true"))
        self.assertIn("EDGE (2G); speed 236.5 and signal 9", text(box(1, 1, nested)))
        self.assertIn("getConnectionProperties: not understood", text(box(1, 1, REPLY + "    uint32 1\n")))

    def test_errors_are_named(self):
        b = "## box.getPresenceStatus\n Error org.freedesktop.DBus.Error.NoReply: Did not receive a reply\n"
        t = text(b)
        self.assertIn("getPresenceStatus: no answer in time", t)
        self.assertIn("gives no state", t)

    def test_nothing_private(self):
        t = text(box(1, 1, props(1, 4, 7200, 63)), WIFI)
        for secret in ("SECRET", "02:00", "02005e", "5eff", "2a01", "8.8.", "5345", "\x1b"):
            self.assertNotIn(secret, t)
        self.assertIn("public (hidden)", t)

    def test_other_firmware_and_cut(self):
        self.assertIn("not checked on it", text(firmware="NAC_41.5"))
        t = nc.understand(nc.sections(reading(box(1, 1, props(1, 4, 7200, 63)), WIFI, end="")[:900]))
        self.assertFalse(t["complete"])
        self.assertIn("INCOMPLETE", nc.report(t))

    def test_not_read_is_not_none(self):
        broken = reading().replace(" default via 192.168.193.1 dev usb0 metric 5\n read ok", " sh: ip: not found")
        t = nc.report(nc.understand(nc.sections(broken)))
        self.assertIn("Way out to the internet: not read", t)
        t = nc.report(nc.understand(nc.sections(reading()[:120])))
        for wrong in ("no default route", "On USB: no\n", "servers: none", "not seen on USB", "not running"):
            self.assertNotIn(wrong, t)
        self.assertIn("Telematics box: not read", t)

    def test_watch_agrees_with_the_report(self):
        for connection, p, word in ((6, props(0, 4, 1, 1), "HSPA (3G), no data channel"), (1, REPLY, "unknown"),
                                    (6, props(0, 1, 0, 0, "false"), "silent"), (6, props(1, 0, 1, 1), "type 0, data channel open"),
                                    (6, props(1, 5, 1, 1, "false"), "HSPA+ (3G), data channel open")):
            states, _ = nc.one_line(nc.understand(nc.sections(reading(box(1, connection, p)))))
            self.assertEqual(states["Box"], word)

    def test_any_cut_gives_a_report(self):
        whole = reading(box(1, 1, props(1, 4, 7200, 63)), WIFI)
        for n in range(0, len(whole) - 8, 7):
            r = nc.understand(nc.sections(whole[:n]))
            self.assertFalse(r["complete"])
            nc.report(r)
            nc.one_line(r)

    def test_a_name_cannot_pass_for_a_title(self):
        self.assertEqual(list(nc.sections("## a\n ## end\n x\n## b\n## end\n")), ["a", "b", "end"])


class Test(unittest.TestCase):
    def names(self, services, route="wlan0"):
        return nc.testable(nc.understand(nc.sections(reading(services=services, route=route))))

    def test_only_wifi_or_phone(self):
        self.assertEqual(self.names(WIFI), ["wlan0"])
        self.assertEqual(self.names(service("wifi", "a", "online", "usb0", "x")), [])        # the box
        self.assertEqual(self.names(service("ethernet", "a", "online", "wlan0", "x")), [])
        self.assertEqual(self.names(service("gadget", "a", "online", "wlan0", "x")), [])
        self.assertEqual(self.names(service("wifi", "a", "idle", "wlan0", "x")), [])
        self.assertEqual(self.names(service("wifi", "a", "online", "wlan0; reboot", "x")), [])


class Script(unittest.TestCase):
    def test_reads_only(self):
        """The script sent to the NAC names no method or topic that acts, and writes to no file."""
        code = (Path(nc.__file__).parent / "scripts/read.sh").read_text()
        for word in ("connectToNetwork", "disconnectFromNetwork", "sendPopupResponse", "requestClosePopups", "getInfo", "mosquitto",
                     "systemctl", "location", "btel", "iptables", "connmanctl"):
            self.assertNotIn(word, code)
        self.assertNotRegex(code.replace("2>/dev/null", "").replace("2>&1", ""), r"(?<![-0-9])>>?\s*[/$\"\w]")


if __name__ == "__main__":
    unittest.main()

import evdev
from evdev import UInput, AbsInfo, ecodes

dev = None
for path in evdev.list_devices():
    d = evdev.InputDevice(path)
    if d.info.vendor == 0x044f and d.info.product == 0xb655:
        dev = d
        break
    d.close()

if not dev:
    raise SystemExit("Thrustmaster FGT Rumble 3-in-1 (044f:b655) not found")

cap = {
    ecodes.EV_KEY: [
        ecodes.BTN_A, ecodes.BTN_B, ecodes.BTN_X, ecodes.BTN_Y,
        ecodes.BTN_TL, ecodes.BTN_TR, ecodes.BTN_SELECT, ecodes.BTN_START,
        ecodes.BTN_MODE, ecodes.BTN_THUMBL, ecodes.BTN_THUMBR,
    ],
    ecodes.EV_ABS: [
        (ecodes.ABS_X,     AbsInfo(0, -32768, 32767, 16, 128, 0)),
        (ecodes.ABS_Y,     AbsInfo(0, -32768, 32767, 16, 128, 0)),
        (ecodes.ABS_RX,    AbsInfo(0, -32768, 32767, 16, 128, 0)),
        (ecodes.ABS_RY,    AbsInfo(0, -32768, 32767, 16, 128, 0)),
        (ecodes.ABS_Z,     AbsInfo(0, 0, 255, 0, 0, 0)),
        (ecodes.ABS_RZ,    AbsInfo(0, 0, 255, 0, 0, 0)),
        (ecodes.ABS_HAT0X, AbsInfo(0, -1, 1, 0, 0, 0)),
        (ecodes.ABS_HAT0Y, AbsInfo(0, -1, 1, 0, 0, 0)),
    ],
}

ax_x  = dev.absinfo(ecodes.ABS_X)
ax_y  = dev.absinfo(ecodes.ABS_Y)   # gas pedal -> RT (ABS_RZ)
ax_rz = dev.absinfo(ecodes.ABS_RZ)  # brake pedal -> LT (ABS_Z)

def scale_stick(v, info):
    norm = (v - info.min) / max(1, info.max - info.min)
    return max(-32768, min(32767, int(round(norm * 65535 - 32768))))

def scale_inv_trigger(v, info):
    norm = (info.max - v) / max(1, info.max - info.min)
    return max(0, min(255, int(round(norm * 255))))

btn_map = {
    0x130: ecodes.BTN_A,      0x131: ecodes.BTN_B,
    0x133: ecodes.BTN_X,      0x134: ecodes.BTN_Y,
    0x136: ecodes.BTN_TL,     0x137: ecodes.BTN_TR,
    0x13a: ecodes.BTN_SELECT, 0x13b: ecodes.BTN_START,
    0x13c: ecodes.BTN_MODE,
}

ui = UInput(cap, name="Microsoft X-Box 360 pad", vendor=0x045e, product=0x028e, version=0x0110, bustype=ecodes.BUS_USB)
dev.grab()
print("Virtual Xbox 360 pad active (press Ctrl+C to stop)")

try:
    for e in dev.read_loop():
        if e.type == ecodes.EV_KEY and e.code in btn_map:
            ui.write(ecodes.EV_KEY, btn_map[e.code], e.value)
        elif e.type == ecodes.EV_ABS:
            if e.code == ecodes.ABS_X:
                ui.write(ecodes.EV_ABS, ecodes.ABS_X, scale_stick(e.value, ax_x))
            elif e.code == ecodes.ABS_Y:
                ui.write(ecodes.EV_ABS, ecodes.ABS_RZ, scale_inv_trigger(e.value, ax_y))
            elif e.code == ecodes.ABS_RZ:
                ui.write(ecodes.EV_ABS, ecodes.ABS_Z, scale_inv_trigger(e.value, ax_rz))
            elif e.code in (ecodes.ABS_HAT0X, ecodes.ABS_HAT0Y):
                ui.write(ecodes.EV_ABS, e.code, e.value)
        elif e.type == ecodes.EV_SYN:
            ui.syn()
finally:
    dev.ungrab()
    ui.close()
    dev.close()

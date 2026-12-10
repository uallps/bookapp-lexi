#!/usr/bin/env python3
"""Busca un control de la ventana de BookApp por su papel y su nombre (accesibilidad AT-SPI) y lo usa.

Así la prueba de Linux no depende de las posiciones: sirve aunque cambie el diseño.
  linux-at.py dump                         lista los controles visibles (diagnóstico)
  linux-at.py press <papel> <nombre> [n]   pulsa el control n (desde 0) con ese nombre
  linux-at.py click <papel> <nombre> [n]   lo lleva a la vista y hace clic en su centro
  linux-at.py type  <papel> <nombre> <texto> [n]   clic en el campo, borra lo que tenga y escribe
  linux-at.py has   <papel> <nombre>       termina con error si no está
Papeles: button (botón), check (casilla), text (campo), label (texto).
Un * al principio o al final del nombre vale por cualquier texto («1984*», «*Ajustes»);
en un campo se compara su texto de ayuda.
"""
import subprocess
import sys
import time

import pyatspi

ROLES = {
    "button": {pyatspi.ROLE_PUSH_BUTTON, pyatspi.ROLE_TOGGLE_BUTTON, pyatspi.ROLE_LINK},
    "check": {pyatspi.ROLE_CHECK_BOX, pyatspi.ROLE_TOGGLE_BUTTON, pyatspi.ROLE_SWITCH}
    if hasattr(pyatspi, "ROLE_SWITCH") else {pyatspi.ROLE_CHECK_BOX, pyatspi.ROLE_TOGGLE_BUTTON},
    "text": {pyatspi.ROLE_ENTRY, pyatspi.ROLE_TEXT, pyatspi.ROLE_PASSWORD_TEXT, pyatspi.ROLE_SPIN_BUTTON},
    "label": {pyatspi.ROLE_LABEL, pyatspi.ROLE_STATIC},
}
TOP, BOTTOM = 60, 580   # zona útil de la ventana (800x600 en la esquina superior izquierda)
BORDER = 5              # GTK da las posiciones dentro de la ventana, sin su borde


def app():
    desktop = pyatspi.Registry.getDesktop(0)
    for _ in range(20):
        for a in desktop:
            if a is not None and a.name and "bookapp" in a.name.lower():
                return a
        time.sleep(0.5)
    sys.exit("BookApp no aparece en el bus de accesibilidad")


def showing(e):
    try:
        s = e.getState()
        return s.contains(pyatspi.STATE_SHOWING) and s.contains(pyatspi.STATE_VISIBLE)
    except Exception:
        return False


def walk(e, depth=0):
    if depth > 60 or e is None:
        return
    try:
        kids = list(e)
    except Exception:
        return
    for k in kids:
        if k is None or not showing(k):
            continue
        yield k, depth
        yield from walk(k, depth + 1)


def placeholder(e):
    try:
        attrs = dict(a.split(":", 1) for a in e.getAttributes() if ":" in a)
    except Exception:
        attrs = {}
    return attrs.get("placeholder-text") or attrs.get("placeholder") or ""


def text_of(e):
    try:
        t = e.queryText()
        return t.getText(0, t.characterCount)
    except Exception:
        return ""


def names(e, role):
    out = [e.name or ""]
    if role == "text":
        out += [placeholder(e), e.description or ""]
    if role == "label":
        out.append(text_of(e))
    return out


def same(candidate, target):
    candidate = (candidate or "").strip()
    if target.startswith("*") and target.endswith("*") and len(target) > 1:
        return target[1:-1] in candidate
    if target.startswith("*"):
        return candidate.endswith(target[1:])
    if target.endswith("*"):
        return candidate.startswith(target[:-1])
    return candidate == target


def extents(e):
    c = e.queryComponent()
    try:
        x = c.getExtents(pyatspi.WINDOW_COORDS)
    except Exception:
        x = c.getExtents(pyatspi.DESKTOP_COORDS)
    return x.x, x.y, x.width, x.height


def find(role, target, nth=0):
    for _ in range(10):
        hits = [e for e, _ in walk(app()) if e.getRole() in ROLES[role]
                and any(same(n, target) for n in names(e, role))]
        if len(hits) > nth:
            return hits[nth]
        time.sleep(0.5)
    sys.exit(f"No está {role} «{target}» (n.º {nth})")


def xdo(*args):
    subprocess.run(["xdotool", *args], check=True)


def into_view(e):
    """Desplaza la pantalla con la rueda hasta que el control quede dentro de la ventana."""
    for _ in range(40):
        x, y, w, h = extents(e)
        if TOP <= y and y + h <= BOTTOM:
            return x + w // 2 + BORDER, y + h // 2 + BORDER
        xdo("mousemove", "520", "320", "click", "5" if y + h > BOTTOM else "4")
        time.sleep(0.25)
    sys.exit("No se puede llevar el control a la vista")


def click(e):
    x, y = into_view(e)
    time.sleep(0.4)
    xdo("mousemove", str(x), str(y), "click", "1")


def press(e):
    try:
        a = e.queryAction()
        if a.nActions > 0:
            a.doAction(0)
            return
    except NotImplementedError:
        pass
    click(e)


def set_text(e, text):
    """Cambia el texto del campo por accesibilidad, como si se hubiera escrito. False si no se puede."""
    try:
        e.queryEditableText().setTextContents(text)
    except Exception:
        return False
    # Al guardar, la pantalla se puede volver a construir y el campo ya no es el mismo objeto.
    time.sleep(1.0)
    return True


def dump():
    for e, depth in walk(app()):
        role = e.getRoleName()
        try:
            x, y, w, h = extents(e)
        except Exception:
            x = y = w = h = -1
        extra = [placeholder(e)] if e.getRole() in ROLES["text"] else []
        if e.getRole() in ROLES["label"]:
            extra.append(text_of(e))
        print(f"{'  ' * min(depth, 30)}{role} | {e.name!r} | {' | '.join(extra)} | {x},{y} {w}x{h}")


def main(argv):
    if not argv or argv[0] == "dump":
        return dump()
    act, role, target = argv[0], argv[1], argv[2]
    if act == "type":
        text = argv[3]
        nth = int(argv[4]) if len(argv) > 4 else 0
        field = find(role, target, nth)
        if set_text(field, text):
            if text_of(find(role, target, nth)) != text:
                sys.exit(f"El campo «{target}» no ha quedado con «{text}»")
        else:
            click(field)
            time.sleep(0.8)
            xdo("key", "--delay", "150", "ctrl+a", "BackSpace")
            xdo("type", "--delay", "60", text)
    else:
        nth = int(argv[3]) if len(argv) > 3 else 0
        e = find(role, target, nth)
        if act == "press":
            press(e)
        elif act == "click":
            click(e)
    time.sleep(1.2)


if __name__ == "__main__":
    main(sys.argv[1:])

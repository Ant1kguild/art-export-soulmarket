"""Квадрат лица для строк Отряда и Коллекции (П-7): глаза 50 %/42 %, голова ~58 % стороны."""
import cv2, json, sys
CASC = cv2.CascadeClassifier(cv2.data.haarcascades + 'haarcascade_frontalface_default.xml')
ALT = cv2.CascadeClassifier(cv2.data.haarcascades + 'haarcascade_frontalface_alt2.xml')

def crop_for(path, frame=256):
    img = cv2.imread(path); h0, w0 = img.shape[:2]
    g = cv2.equalizeHist(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY))
    faces = []
    for c in (CASC, ALT):
        faces = c.detectMultiScale(g, 1.08, 5, minSize=(w0 // 8, w0 // 8))
        if len(faces): break
    k = frame / w0
    if len(faces):
        x, y, w, h = max(faces, key=lambda f: f[2] * f[3] - 4 * abs(f[0] + f[2] / 2 - w0 / 2))
        fx, eye_y, fw = (x + w / 2) * k, (y + 0.40 * h) * k, w * k
        side = max(160, 2.5 * fw); src = 'face'
    else:
        fx, eye_y, side, src = frame / 2, 0.42 * frame, 200, 'uniform'
    side = int(round(min(200, max(128, side))))
    cx, cy = fx, eye_y + (0.5 - 0.42) * side
    half = side // 2
    cx = int(round(min(frame - (side - half), max(half, cx))))
    cy = int(round(min(frame - (side - half), max(half, cy))))
    return {'cx': cx, 'cy': cy, 'side': side}, src

if __name__ == '__main__':
    res = {}
    for p in sys.argv[1:]:
        c, s = crop_for(p); res[p] = (c, s); print(p.split('/')[-1], c, s)

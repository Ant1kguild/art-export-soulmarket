"""Собственные схемы направления S01, не игровые ресурсы. Pillow 12.1.1."""
from pathlib import Path
from math import sin, cos, pi
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
OUT = Path(__file__).resolve().parent
FONTS = ROOT / 'game/ui/theme/fonts'
BG, MID, TOP = '#142329', '#263B42', '#40575A'
TEXT, SECOND, GOLD = '#EEE5C9', '#DED1AD', '#E0A53A'
RARITY = ['#9AA0A6','#5DAA55','#3F82D6','#7A4FD0','#C04BBE','#E5B93C','#D8354A','#DDEBFF','#F4F1E6','#FFFFFF','#1B1440']
NAMES = ['Обычный','Необычный','Редкий','Эпический','Героический','Легендарный','Мифический','Небесный','Первородный','Вознесённый','Галактический']
FEATURES = ['Гладкая плита','Внешние плечики','1 зарубка','2-я зарубка','3-я зарубка','Внутренний обод','Боковые шипы','Третий обод','Нижний киль','Верхние лучи','Разрыв + пыль']

def font(n=20, bold=False):
    return ImageFont.truetype(str(FONTS / ('NotoSans-Bold.ttf' if bold else 'NotoSans-Regular.ttf')), n)

def text(d, xy, s, n=20, fill=TEXT, bold=False):
    d.text(xy,s,font=font(n,bold),fill=fill)

def base(size,title,sub):
    im=Image.new('RGB',size,BG); d=ImageDraw.Draw(im)
    text(d,(36,20),title,32,bold=True);text(d,(36,70),sub,18)
    return im,d

def frame(d,x,y,r,col):
    # Накопительная форма; каждая ступень сохраняет предыдущие признаки.
    w,h=100,118
    d.polygon([(x+8,y),(x+w,y),(x+w,y+h-8),(x+w-8,y+h),(x,y+h),(x,y+8)],fill=MID)
    d.line([(x+8,y),(x+w,y),(x+w,y+h-8),(x+w-8,y+h),(x,y+h),(x,y+8),(x+8,y)],fill=TEXT,width=6)
    d.line([(x+8,y+2),(x+w-2,y+2),(x+w-2,y+h-8),(x+w-8,y+h-2),(x+2,y+h-2),(x+2,y+8),(x+8,y+2)],fill=col,width=2)
    # Светлая несущая кромка сохраняет доступность тёмных редкостей.
    d.line([(x+8,y+4),(x+w-4,y+4)],fill=TEXT,width=3)
    if r>=1:
        for xx in (x-6,x+w-6):d.rectangle((xx,y+12,xx+12,y+30),fill=col,outline=TEXT,width=2)
    for i in range(min(max(r-1,0),3)):
        xx=x+16+22*i
        d.polygon([(xx,y-6),(xx+9,y-6),(xx+9,y+10),(xx,y+17)],fill=TEXT)
    if r>=5:d.rectangle((x+10,y+22,x+w-10,y+h-10),outline=TEXT,width=3)
    if r>=6:
        for xx,sgn in ((x,-1),(x+w,1)):
            d.polygon([(xx,y+48),(xx+sgn*13,y+59),(xx,y+70)],fill=col,outline=TEXT,width=2)
    if r>=7:d.rectangle((x+17,y+29,x+w-17,y+h-17),outline=TEXT,width=2)
    if r>=8:d.polygon([(x+40,y+h),(x+50,y+h+14),(x+60,y+h)],fill=TEXT)
    if r>=9:
        for dx in (-20,0,20):d.line((x+50+dx,y-9,x+50+dx*1.3,y-24+abs(dx)*.3),fill=TEXT,width=4)
    if r>=10:
        d.rectangle((x+w-7,y+80,x+w+3,y+96),fill=BG)
        for dx,dy in [(13,-12),(32,-27),(83,-18),(110,40),(-10,80),(86,136)]:
            d.ellipse((x+dx-2,y+dy-2,x+dx+2,y+dy+2),fill='#E8E4FF')
    d.ellipse((x+37,y+49,x+63,y+75),outline=SECOND,width=2)

# Machado et al. severity 1, линейный sRGB, полная дихромазия.
MATRICES = {
 'Протанопия':((.152286,1.052583,-.204868),(.114503,.786281,.099216),(-.003882,-.048116,1.051998)),
 'Дейтеранопия':((.367322,.860646,-.227968),(.280085,.672501,.047413),(-.011820,.042940,.968881)),
 'Тританопия':((1.255528,-.076749,-.178779),(-.078411,.930809,.147602),(.004733,.691367,.303900)),
}

def simulate(im,kind):
    def linear(v):
        v/=255
        return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4
    def encode(v):
        v=max(0,min(1,v));return round(255*(12.92*v if v<=.0031308 else 1.055*v**(1/2.4)-.055))
    cache={}
    for rgb in im.get_flattened_data():
        if rgb in cache:continue
        v=[linear(c) for c in rgb]
        if kind=='Серый':
            a=encode(sum(c*w for c,w in zip(v,(.2126,.7152,.0722))));cache[rgb]=(a,a,a)
        else:cache[rgb]=tuple(encode(sum(c*w for c,w in zip(v,row))) for row in MATRICES[kind])
    res=Image.new('RGB',im.size);res.putdata([cache[c] for c in im.get_flattened_data()]);return res

def ladder():
    im,d=base((1820,1370),'SOULMARKED / Лестница формы · 11 редкостей','Кандидат S01 · 5 вариантов × 11 рамок · статичный эскиз 100×118 px · не финальный ассет')
    for i,(name,feature) in enumerate(zip(NAMES,FEATURES)):
        x=180+i*146;text(d,(x,110),f'{i+1:02} {name}',13,bold=True);text(d,(x,135),feature,12)
    for j,kind in enumerate(['Цвет','Серый',*MATRICES]):
        strip=Image.new('RGB',(1640,205),BG);sd=ImageDraw.Draw(strip)
        for r,col in enumerate(RARITY):frame(sd,24+r*146,40,r,col)
        if j:strip=simulate(strip,kind)
        y=180+j*218;im.paste(strip,(165,y));text(d,(24,y+75),kind,16)
    text(d,(36,1295),'Накопление: каждый ранг сохраняет предыдущие признаки. Галактический: светлый несущий обод + тёмная масса.',18)
    text(d,(36,1323),'Серый — относительная яркость. Симуляции — Machado 2009, severity 1. Геометрия одинакова во всех пяти рядах.',16)
    im.save(OUT/'rarity-ladder.png')

MATERIALS=['М1 · Сланцевая плита','М2 · Выемка камня','М3 · Тяжёлая ткань','М4 · Костяная вставка','М5 · Чеканная охра','М6 · Стекло души']
ORNAMENTS=['О1 · Скол угла','О2 · Зарубки','О3 · Ободы','О4 · Шипы','О5 · Киль','О6 · Лучи','О7 · Пунктир Предела','О8 · Медальон','О9 · Шов','О10 · Звёздный разрыв']

def moodboard():
    im,d=base((1600,1400),'SOULMARKED / Материя дороги','Один лист направления · собственные схемы по библии и лору · свет слева сверху · крупные плоскости')
    for i,title in enumerate(MATERIALS):
        x=36+(i%3)*520;y=120+(i//3)*260
        text(d,(x,y),title,22,bold=True)
        box=(x,y+42,x+480,y+205)
        d.rectangle(box,fill=MID)
        if i==0:
            d.polygon([(x,y+65),(x+65,y+42),(x+480,y+42),(x+480,y+160),(x+400,y+205),(x,y+205)],fill=TOP)
            d.line((x+65,y+45,x+475,y+45),fill=SECOND,width=5)
            d.line([(x+340,y+45),(x+310,y+91),(x+350,y+126)],fill=BG,width=5)
        elif i==1:
            d.rectangle((x+18,y+63,x+463,y+185),fill=BG)
            d.line((x+18,y+185,x+463,y+185),fill=SECOND,width=3)
        elif i==2:
            d.polygon([(x,y+42),(x+480,y+42),(x+455,y+193),(x+370,y+185),(x+210,y+205),(x,y+189)],fill='#35474A')
            for q in range(8):d.line((x+20+q*53,y+60,x+40+q*53,y+180),fill=TOP,width=5)
            d.rectangle((x+320,y+85,x+430,y+160),fill='#64736B')
            for q in range(7):d.line((x+323+q*16,y+80,x+328+q*16,y+90),fill=TEXT,width=2)
        elif i==3:
            d.polygon([(x+15,y+65),(x+455,y+65),(x+470,y+170),(x+30,y+185)],fill=SECOND)
            d.line((x+35,y+85,x+445,y+85),fill=BG,width=3)
        elif i==4:
            d.ellipse((x+170,y+55,x+310,y+195),fill=GOLD,outline=TEXT,width=4)
            d.rectangle((x+220,y+105,x+260,y+145),outline=BG,width=6)
        else:
            d.polygon([(x+180,y+70),(x+290,y+48),(x+330,y+165),(x+210,y+195)],fill=TOP,outline='#CFE7FF',width=4)
            d.ellipse((x+222,y+93,x+268,y+152),outline='#CFE7FF',width=5)
            d.ellipse((x+248,y+104,x+294,y+163),outline='#CFE7FF',width=5)
    text(d,(36,665),'Орнамент · 10 деталей, вне поля текста',25,bold=True)
    for i,name in enumerate(ORNAMENTS):
        x=36+(i%5)*310;y=715+(i//5)*175
        text(d,(x,y),name,16,bold=True)
        xx,yy=x+105,y+90
        if i==0:d.line([(xx-35,yy+30),(xx-35,yy-10),(xx-15,yy-30),(xx+35,yy-30)],fill=TEXT,width=5)
        elif i==1:
            for q in range(3):d.line((xx-25+q*23,yy+20,xx-10+q*23,yy-20),fill=TEXT,width=6)
        elif i==2:
            for q in range(3):d.rectangle((xx-45+q*10,yy-30+q*10,xx+45-q*10,yy+30-q*10),outline=TEXT,width=3)
        elif i==3:d.polygon([(xx-40,yy+20),(xx,yy-25),(xx+40,yy+20)],outline=TEXT,width=4)
        elif i==4:d.polygon([(xx-30,yy-20),(xx,yy+30),(xx+30,yy-20)],outline=TEXT,width=4)
        elif i==5:
            for q in range(5):d.line((xx,yy+25,xx+cos(pi+q*pi/4)*45,yy+sin(pi+q*pi/4)*45),fill=TEXT,width=4)
        elif i==6:
            for q in range(5):d.line((xx-50+q*23,yy,xx-38+q*23,yy),fill=TEXT,width=4)
        elif i==7:d.ellipse((xx-32,yy-32,xx+32,yy+32),outline=TEXT,width=4)
        elif i==8:
            d.line((xx-60,yy,xx+60,yy),fill=TEXT,width=3)
            for q in range(6):d.line((xx-50+q*20,yy-8,xx-45+q*20,yy+8),fill=TEXT,width=3)
        else:
            d.line((xx-50,yy,xx-12,yy),fill=TEXT,width=4);d.line((xx+12,yy,xx+50,yy),fill=TEXT,width=4)
            for dx,dy in [(-7,-20),(3,16),(15,-12)]:d.ellipse((xx+dx,yy+dy,xx+dx+4,yy+dy+4),fill=TEXT)
    text(d,(36,1080),'Три образца панелей · 3 уровня массы; текст лежит на ровном поле',24,bold=True)
    for i,(title,desc) in enumerate([('Плита / окно','Скол + медальон'),('Выемка / строка','Пунктир Предела'),('Ткань / вкладка','Шов + выбранный край')]):
        x=36+i*520;y=1140
        d.rectangle((x,y,x+480,y+166),fill=TOP if i==0 else MID)
        if i==0:d.polygon([(x,y),(x+22,y),(x,y+22)],fill=BG);d.ellipse((x+420,y+20,x+455,y+55),outline=TEXT,width=3)
        if i==1:
            d.rectangle((x+14,y+14,x+465,y+149),fill=BG)
            for xx in range(x+24,x+450,30):d.line((xx,y+130,xx+15,y+130),fill=TEXT,width=3)
        if i==2:
            d.line((x,y+162,x+480,y+162),fill=GOLD,width=4)
            for xx in range(x+16,x+470,22):d.line((xx,y+12,xx+6,y+22),fill=SECOND,width=2)
        text(d,(x+24,y+42),title,23,bold=True);text(d,(x+24,y+88),desc,18)
    text(d,(36,1350),'Контур — тёмный камень; свет кости — читаемая кромка; золото — только основное действие / выбранное / фокус.',17)
    im.save(OUT/'world-moodboard.png')

STYLES=[('число удара',28,'#EEE5C9','1.25K','number.pop > number.rise > number.fade'),('число крита',45,'#E5463C','2.50K','number.pop > number.rise > number.fade'),('число урона в секунду',18,SECOND,'1.25K /с','value.refresh > value.hold > value.replace'),('число здоровья врага',20,TEXT,'7.45K / 12.5K','value.refresh > value.hold > value.replace'),('число золота',24,GOLD,'+1.25K','number.pop > reward.fly > number.fade'),('число душ',24,'#CFE7FF','+125','number.pop > reward.fly > number.fade')]

def storyboard():
    im,d=base((1600,1510),'SOULMARKED / Раскадровка чисел','Шесть стилей из kit §1 · кадры направления, не снимки Godot · pt = px только в этом листе 1×')
    cols=[420,820,1220]
    for x,title in zip(cols,['01 · Появление','02 · Пик / удержание','03 · Исчезновение']):text(d,(x-75,115),title,20,bold=True)
    for i,(name,size,color,value,motion) in enumerate(STYLES):
        y=165+i*207
        text(d,(32,y+10),name,19,bold=True);text(d,(32,y+44),f'{size} pt · tnum · обводка 2 px',15)
        if i in (4,5):text(d,(32,y+74),'Баланс: 16 pt, не летит',15)
        for k,x in enumerate(cols):
            d.rectangle((x-75,y,x+280,y+145),fill=MID)
            # Условная каменная сцена: число без собственной подложки.
            d.polygon([(x-75,y+100),(x+20,y+80),(x+150,y+110),(x+280,y+70),(x+280,y+145),(x-75,y+145)],fill=TOP)
            visible=not(k==2 and i not in (2,3))
            if visible:
                n=round(size*(1.3 if k==0 and i not in (2,3) else 1))
                xx=x-20+(40 if k==2 and i in (4,5) else 0); yy=y+62-(30 if k==1 and i not in (2,3) else 0)
                if i==3:
                    d.rectangle((x-45,y+49,x+242,y+96),fill=BG)
                    d.rectangle((x-45,y+49,x+130,y+96),fill='#C2552B')
                if i==1:
                    for dx,dy in [(-18,-10),(185,0),(110,-22)]:d.line((xx+dx,yy+dy,xx+dx+8,yy+dy-13),fill=TEXT,width=3)
                f=font(n,True)
                d.text((xx,yy+2),value,font=f,fill=BG,stroke_width=2,stroke_fill=BG)
                d.text((xx,yy),value,font=f,fill=color,stroke_width=2,stroke_fill=BG)
            elif i in (4,5):
                d.ellipse((x+205,y+15,x+255,y+65),outline=TEXT,width=4)
                text(d,(x-40,y+105),'Прибытие к своей плашке',14)
            else:text(d,(x-40,y+105),'Число ушло; сцена видна',14)
            if i in (2,3):time=['0 мс · новое значение','120 мс · читается','700 мс · до следующего'][k]
            elif i in (4,5):time=['0 мс · 1.3×','120 мс · 1.0×','700 мс · в плашке'][k]
            else:time=['0 мс · 1.3×','120 мс · 1.0×','700 мс · alpha 0'][k]
            text(d,(x-65,y+153),time,15)
        text(d,(420,y+180),motion,15)
    text(d,(32,1430),'Подъём 48 pt / 700 мс; fade последние 210 мс. Крит отличается осколками и размером, даже без цвета.',18)
    text(d,(32,1460),'При reduced motion: статичный показ без подъёма; счётчики ждут подтверждения. Полное покрытие состояний — следующая веха.',16)
    im.save(OUT/'number-storyboard.png')

if __name__=='__main__':
    # Noto Sans имеет равные advances цифр и без RAQM/OpenType shaping.
    for size in (16,18,20,24,28,45):
        for bold in (False,True):
            assert len({font(size,bold).getlength(c) for c in '0123456789'}) == 1
    ladder();moodboard();storyboard()

"""Original mono sound library. Run with Blender's standalone Python and NumPy."""
import numpy as np, math, wave
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'audio'
out.mkdir(exist_ok=True)
rng=np.random.default_rng(34919)
rate=32000
pi=np.pi
tau=2*pi
sin=np.sin
exp=np.exp

def time(dur): return np.arange(round(rate*dur))/rate
def noise(t,lo,hi):
    # FFT-band shaping gives periodic noise with no discontinuity at wrap.
    f=np.fft.rfftfreq(len(t),1/rate)
    mag=exp(-(f/hi)**4)*(1-exp(-(f/lo)**4))
    n=np.fft.irfft(mag*np.fft.rfft(rng.standard_normal(len(t))),len(t))
    return n/n.std()

def env(t,attack,decay):
    return (1-exp(-np.maximum(t,0)/attack))*exp(-np.maximum(t,0)/decay)
def sweep(t,base,delta,fall):
    return tau*(base*t+delta*fall*(1-exp(-t/fall)))
def echo(x,duration,amount):
    t=time(duration)
    impulse=noise(t,270,4300)*env(t,.018,duration*.16)
    impulse[:int(rate*.015)]=0
    impulse*=amount/np.linalg.norm(impulse)
    impulse[0]=1.
    for d,v in [(.033,.4),(.068,.25),(.129,.18)]:
        impulse[round(d*rate)]+=amount*v
    n=len(x)+len(impulse)-1
    return np.fft.irfft(np.fft.rfft(x,n)*np.fft.rfft(impulse,n),n)
def save(name,x,volume=.88,loop=False):
    x=x-x.mean()
    if not loop:
        x[:20]*=np.linspace(0,1,20)
        x[-640:]*=np.linspace(1,0,640)**2
    x=x/max(abs(x.min()),x.max())*volume
    with wave.open(str(out/(name+'.wav')),'wb') as w:
        w.setparams((1,2,rate,len(x),'NONE','NONE'))
        w.writeframes((x*32767).astype('<i2').tobytes())
def latch(t,at,f,tail=.023):
    u=t-at
    return env(u,.0004,tail)*(.5*noise(t,1550,7200)+.65*sin(tau*f*u)+.32*sin(tau*2.71*f*u)+.5*noise(t,250,850))
def bell(t,f,delay,d,attack=.005):
    u=t-delay
    return env(u,attack,d)*sum(a*sin(tau*f*h*u) for h,a in [(1,1),(2.015,.34),(4.09,.14),(6.36,.055)])
for name,base,decay,top,crack,power,distance in [
    ('pistol',139,.074,9000,.013,1.3,.33),
    ('smg',166,.045,6600,.011,1.75,.2),
    ('pump',63,.175,8100,.046,2.1,.49),
    ('rifle',103,.086,10400,.022,2.6,.28),
    ('lmg',75,.105,6200,.027,2.9,.32)]:
    t=time(.89 if name=='pump' else .39)
    x=1.05*env(t,.00045,crack)*noise(t,1000,top)
    x+=env(t,.001,decay)*(.84*sin(sweep(t,base,330,.008))+.49*noise(t,90,650))
    x+=.48*env(t,.0015,decay*.67)*noise(t,500,3000)
    x=np.tanh(power*x)
    x+=.21*latch(t,.034,1320,.011)+.12*latch(t,.06,694,.019)
    if name=='pump':
        x+=.4*latch(t,.355,430,.032)+.5*latch(t,.546,663,.029)+.15*noise(t,1100,4900)*env(t-.348,.088,.09)
    save(name,echo(x,.37,distance),.96)

for name,dur,hits in [
    ('reload',.91,[(0,970,.8),(.084,568,.57),(.36,391,.85),(.39,932,.92),(.654,690,.61),(.752,1570,1.)]),
    ('switch',.27,[(0,380,.42),(.116,718,.88),(.145,1211,.57)]),
    ('empty',.15,[(0,1520,.9),(.023,680,.55)]),
    ('buy',.48,[(0,575,.7),(.048,1284,.4)])]:
    t=time(dur)
    x=sum(amp*latch(t,at,f,.019) for at,f,amp in hits)
    x+=.25*noise(t,260,2500)*env(t,.028,.068)
    if name=='reload': x+=.3*noise(t,1300,5200)*env(t-.57,.041,.05)
    if name=='buy': x+=bell(t,659.25,.04,.087)+bell(t,987.77,.15,.101)
    save(name,x,.78)
t=time(.31)
save('step',.75*noise(t,45,340)*env(t,.003,.054)+.32*noise(t,700,6400)*env(t-.016,.026,.057)*(1+.36*sin(tau*76*t)),.72)
save('hit',noise(t,400,4000)*env(t,.0008,.016)+(.47*noise(t,110,930)+sin(sweep(t,89,510,.012)))*env(t,.0009,.053),.91)
for name,base,dur,bend,formant,flutter in [
    ('growl',67,1.09,-19,650,17),
    ('roar',53,1.42,31,880,23),
    ('captain',91,1.58,-27,460,9),
    ('behemoth',42,1.64,-14,315,12),
    ('howler',218,1.87,98,1720,6)]:
    t=time(dur)
    p=t/dur
    f=base+bend*sin(pi*p)+base*(.027*sin(tau*flutter*t)+.048*noise(t,2,11))
    phase=np.cumsum(f)*tau/rate
    throat=sum(sin(phase*h)/h**.8 for h in range(1,13))
    breath=noise(t,formant*.65,formant*1.25)
    x=np.tanh(1.6*(throat+sin(phase*.502)*.44))
    x+=.37*breath*(.62+.34*sin(phase))+.18*noise(t,1200,4100)
    x*=1+.23*sin(tau*flutter*t)
    if name=='captain': x+=.74*sin(tau*137*t)+.56*sin(tau*183*t)
    if name=='behemoth': x+=.98*sin(sweep(t,44,130,.04))+.59*noise(t,100,380)
    if name=='howler': x+=.57*sin(1.497*phase)+.29*sin(2.014*phase)
    x*=sin(pi*p)**.78
    save(name,echo(x,.58,.38),.86)
for name,notes in [('round',[110,164.81,220,261.63]),('revive',[293.66,440,587.33,880]),('death',[146.83,138.59,110,73.42])]:
    t=time(2.36)
    x=sum(bell(t,f,i*(.26 if name=='death' else .105),.44,.01) for i,f in enumerate(notes))
    x+=1.2*sin(sweep(t,55,153,.026))*env(t,.002,.29)
    save(name,echo(x,.72,.61))
t=time(1.82)
save('power',latch(t,0,332)+latch(t,.14,790)+(.88*sin(sweep(t,148,-105,.39))+.42*noise(t,80,650))*sin(pi*t/1.82)**1.7+bell(t,493.88,.81,.23))

T=16
t=time(T)
def periodic(f,mod=0):
    return sin(tau*t*(round(f*T)/T)+mod)
gust=.55+.21*periodic(.125)+.12*periodic(.3125)+.09*periodic(.5)
x=.6*noise(t,50,257)+.34*noise(t,290,1280)+.14*noise(t,1600,5600)
x=x*gust+.12*periodic(416,19*periodic(.25)+11*periodic(.1875))*gust**2
save('wind',x,.84,True)
x=.57*periodic(56)+.32*periodic(112)+.22*periodic(171,2*periodic(.125))+.34*noise(t,42,216)
x*=.77+.13*periodic(3.25)+.08*periodic(.25)
for i in range(8):
    x+=np.roll(latch(t,0,204,.12),round(rate*(i*2+.31)))*.36
save('machinery',x,.8,True)
T=32
t=time(T)
x=.28*periodic(36.6875)+.25*periodic(73.42,1.6*periodic(.125))+.085*noise(t,50,180)
for i,f in enumerate([146.83,220,277.18,329.63,349.23]):
    x+=.24*(.5+.5*periodic((i+1)/T,i))**2*periodic(f,1.33*periodic(.125))
for i in range(16):
    kick=sin(sweep(t[:rate],49,98,.032))*env(t[:rate],.006,.15)
    x[2*i*rate:(2*i+1)*rate]+=kick*(.61 if i%2==0 else .31)
for at,f in [(0,293.66),(2.5,440),(6,466.16),(9,329.63),(12.5,220),(16,293.66),(20,277.18),(21,220),(24,146.83),(27,164.81),(29.5,220)]:
    y=echo(bell(time(7),f,0,1.1,.046),1.6,.69)
    x+=np.roll(np.pad(y,(0,len(x)-len(y))),round(at*rate))*.44
save('music',x,.84,True)
for path in sorted(out.glob('*.wav')):
    with wave.open(str(path),'rb') as wav:
        assert wav.getsampwidth()==2 and wav.getframerate()==32000 and wav.getnchannels()==1
        samples=np.frombuffer(wav.readframes(wav.getnframes()),dtype='<i2')
        assert max(abs(samples))>2000
        print(path.name,len(samples)/32000)

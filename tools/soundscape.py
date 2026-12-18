"""Generate original procedural mono loops and signals. Run from the project root."""
from pathlib import Path
import wave
import numpy as np
rng = np.random.default_rng(17)
rate = 24000
def timeline(seconds):
    return np.arange(round(seconds*rate))/rate
def tone(t, f):
    return np.sin(2*np.pi*f*t)
def noise(t, lo, hi):
    w = np.fft.rfft(rng.normal(size=t.size))
    freq = np.fft.rfftfreq(t.size, 1/rate)
    out = np.fft.irfft(w * (freq > lo) * np.exp(-(freq/hi)**2))
    return out/out.std()
def save(name, y):
    path = Path("assets") / (name + ".wav")
    with wave.open(str(path), "wb") as f:
        f.setparams((1,2,rate,len(y),"NONE",""))
        f.writeframes(np.int16(np.clip(y,-1,1)*31500).tobytes())
t = timeline(14)
rain = .042*noise(t,250,3200)+.021*noise(t,4000,8500)+.038*noise(t,100,520)
for _ in range(890):
    pos=rng.integers(0,len(t)-2000)
    u=t[:1900]
    rain[pos:pos+len(u)]+=tone(u,rng.uniform(900,4700)*(1+u*4))*np.exp(-u*97)*rng.uniform(.01,.13)
save("rain",rain)
t = timeline(6)
y=.16*tone(t,48)+.064*tone(t,96)+.083*noise(t,80,340)
save("engine",y*(.53+.19*tone(t,7))+.15*noise(t,90,890)*np.exp(-((t%.55)*29)))
for name,fs,decay in [("bell",[649,969,1315,1791],2.6),("key",[212,518,1288],25),("horn",[233,294,370,462],1.5)]:
    t=timeline(2)
    y=sum(tone(t,f)*.155 for f in fs)
    env = (1-np.exp(-t*(25 if name=="horn" else 400)))*np.exp(-decay*t)
    save(name, (y+.04*noise(t,50,3500))*env*np.minimum(1,(2-t)*9))
t=timeline(24)
y=np.zeros(t.size)
for beat,k in [(0,55),(0,62),(2,70),(3,69),(5,65),(8,50),(8,57),(10,64),(11,65),(13,62),(16,48),(16,55),(18,63),(19,62),(21,57)]:
    u=t[:rate*6]
    freq=440*2**((k-69)/12)
    a=(tone(u,freq)+.22*tone(u,freq*2.001)+.16*tone(u,freq*3.002))*.11*np.exp(-.84*u)*(1-np.exp(-80*u))
    y+=np.roll(np.pad(a,(0,len(t)-len(a))),beat*rate)
save("radio",y)
t=timeline(.78)
y=(.47*tone(t,87-57*t)+.21*noise(t,60,490))*np.exp(-11*t)
y+=.11*noise(t,330,5500)*np.exp(-8*t)
save("strike",np.tanh(y*.87))

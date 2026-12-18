"""Linha de Cobre. Tema original do T17 em 6/8, duas trilhas sincronizadas.
Execute da raiz com Python e NumPy. Cada camada contém 32 compassos.
"""
from pathlib import Path
from functools import lru_cache
import wave
import numpy as np

SR = 24000
PULSE = .25
LENGTH = int(SR * 32 * 6 * PULSE)
rng = np.random.default_rng(9417)
tape = [np.zeros((LENGTH, 2)) for _ in range(2)]
time = np.arange(SR*4) / SR

# Contrabaixo, três vozes e resposta grave do naipe.
changes = {
    'm':(38,53,57,62,45), 'B':(34,53,58,62,41),
    'g':(31,50,55,58,38), 'A':(33,52,55,61,40),
    'F':(29,53,57,60,36), 'C':(36,52,55,60,43),
    'e':(40,52,55,58,34), 'd':(33,53,57,62,38),
}
form = 'mBgm' 'gAdm' 'mBgA' 'gedA' 'FCmB' 'gCFA' 'BAmg' 'edAA'
# Pausas expostas entre as respostas deixam a percussão dos trilhos passar.
melody = [
 [(62,3),(65,1),(64,1),(62,1)],[(57,4),(58,2)],[(55,2),(58,1),(62,2),(67,1)],[(65,4),(64,1),(62,1)],
 [(58,3),(55,2),(58,1)],[(61,2),(64,1),(67,2),(64,1)],[(65,3),(64,2),(61,1)],[(62,4),(0,2)],
 [(69,3),(69,1),(67,1),(65,1)],[(62,4),(65,2)],[(67,2),(65,1),(62,2),(58,1)],[(61,4),(57,2)],
 [(55,3),(58,2),(62,1)],[(64,3),(67,2),(70,1)],[(69,2),(65,1),(62,2),(65,1)],[(64,4),(0,2)],
 [(65,2),(69,1),(72,3)],[(71,1),(72,1),(71,1),(67,3)],[(69,4),(65,2)],[(62,3),(0,1),(60,1),(62,1)],
 [(58,2),(62,1),(67,3)],[(64,2),(67,1),(72,2),(70,1)],[(69,4),(65,2)],[(64,3),(61,2),(57,1)],
 [(58,2),(62,1),(65,2),(70,1)],[(69,3),(64,2),(61,1)],[(62,3),(65,1),(64,1),(62,1)],[(58,4),(55,2)],
 [(52,2),(55,1),(58,3)],[(57,3),(62,2),(65,1)],[(64,3),(61,2),(58,1)],[(57,3),(0,1),(57,1),(61,1)]
]
assert len(form)==len(melody)==32 and all(sum(n for _,n in bar)==6 for bar in melody)

def put(layer, pulse, y, pan=0):
    start = round((pulse*PULSE+rng.uniform(-.009,.009))*SR)
    pos = np.arange(start,start+len(y))%LENGTH
    tape[layer][pos] += y[:,None]*np.sqrt([1-pan,1+pan])

@lru_cache(None)
def band(lo,hi):
    w=rng.normal(size=SR)
    hz=np.fft.rfftfreq(SR,1/SR)
    y=np.fft.irfft(np.fft.rfft(w)*(1-np.exp(-(hz/lo)**4))*np.exp(-(hz/hi)**4))
    return y/y.std()

# Ataque, cauda, espectro, vibrato em cents, largura.
voices={
 'horn':(.055,.15,[1,.72,.45,.31,.19,.112,.08,.04,.023],12,.23),
 'reed':(.034,.088,[1,.18,.42,.22,.10,.07,.13,.025],7,-.21),
 'bass':(.023,.12,[1,.76,.33,.18,.19,.11,.07,.04],3,.015),
 'bow':(.15,.31,[1,.59,.49,.14,.27,.11,.09,.15],10,.30),
 'keys':(.004,.29,[1,.6,.12,.24,.056,.088,.027],1,-.15)
}
@lru_cache(None)
def instrument(kind,midi,length):
    attack,release,amps,vib,pan=voices[kind]
    t=time[:int((length*PULSE+release*3.8)*SR)]
    f=440*2**((midi-69)/12)
    bend=(.014 if kind=='horn' else .004)*np.exp(-t/.052)
    pitch=1-bend+(.00058*vib)*np.sin(2*np.pi*(4.93*t+.09))*np.minimum(t*3,1)
    phase=np.cumsum(pitch)*2*np.pi*f/SR
    env=(1-np.exp(-t/attack))*np.exp(-np.maximum(0,t-length*PULSE)/release)
    env*=np.clip((t[-1]-t)*35,0,1)
    if kind=='keys':
        env*=np.exp(-t*3.9)
    y=np.zeros(len(t))
    for h,a in enumerate(amps,1):
        bright=np.exp(-np.maximum(0,t-.045)*(.15*h if kind!='bow' else .05*h))
        p=phase*h
        y+=a*bright*(np.sin(p)+.41*np.sin(p*(1.003 if h%2 else .9984)+h*.8))
    return env*(y+.015*np.resize(band(600,2800),len(y)))

def note(layer,pulse,kind,midi,length,velocity):
    put(layer,pulse,instrument(kind,midi,length)*velocity*rng.uniform(.92,1.06),voices[kind][-1])

def drum(pulse,kind,level):
    t=time[:int(.6*SR)]
    if kind=='kick':
        y=np.sin(2*np.pi*(56*t-.76*np.exp(-t*41)))*np.exp(-t*9)+.18*band(75,370)[:len(t)]*np.exp(-t*20)
    elif kind=='rim':
        y=(band(1450,8200)[:len(t)]+np.sin(2*np.pi*1850*t))*np.exp(-t*63)
    else:
        y=(.69*band(750,5700)[:len(t)]+.6*np.sin(2*np.pi*197*t)+.4*np.sin(2*np.pi*342*t))*np.exp(-t*20)
    put(1,pulse,y*level*np.minimum(1,t*630),-.28 if kind=='rim' else .06)

for bar,(symbol,tune) in enumerate(zip(form,melody)):
    root,a,b,c,fifth=changes[symbol]
    p=bar*6
    lift=1 if bar<16 else .61 if bar<24 else 1.04
    for i,k in enumerate([a,b,c]):
        note(0,p+i*.041,'bow',k,5.45,.023)
        for beat in [2,5]:
            note(1,p+beat,'reed',k,.55,.043*lift)
    for beat,key in [(0,root),(3,fifth)]:
        note(0,p+beat,'keys',key+12,1.75,.095 if not beat else .067)
        note(1,p+beat,'bass',key,1.84 if not beat else 1.24,.15*lift)
        drum(p+beat,'kick',.25*lift)
        drum(p+beat+2,'rim',.041*lift)
    for beat,vel in [(1.5,.04),(2.5,.033),(3,.152),(5,.067)]:
        drum(p+beat,'snare',vel*lift)
    if bar%8==7:
        for j in range(5):
            drum(p+4+.36*j,'snare',.043+j*.014)
    beat=p
    for midi,n in tune:
        if midi:
            note(0,beat,'reed' if 8<=bar<24 else 'horn',midi,n*.84,.119)
            if n>=3:
                note(0,beat+.04,'keys',midi+12,1,.036)
            if 8<=bar<16 or bar>=24:
                note(1,beat+.03,'horn',midi-12,n*.78,.084)
        beat+=n

def space(track):
    # Resposta curta de um galpão. A convolução circular mantém a cauda na volta.
    t=time[:SR*2]
    ir=rng.normal(size=len(t))*np.exp(-t*5.7)*(t>.038)
    ir*=.23/np.linalg.norm(ir)
    for delay,amount in [(.043,.14),(.094,.08),(.148,.064)]:
        ir[int(delay*SR)]+=amount
    reverb=np.fft.irfft(np.fft.rfft(ir,n=LENGTH)*np.fft.rfft(track.mean(axis=1)))
    track+=np.stack((reverb,np.roll(reverb,433)),axis=1)
    track[:]=np.tanh(track*1.13)

def save(path,data):
    with wave.open(str(path),'wb') as out:
        out.setparams((2,2,SR,LENGTH,'NONE',''))
        out.writeframes(np.rint(data*32000).astype('<i2').tobytes())
    print(path, 'RMS',round(np.mean(data**2)**.5,4),'pico',round(np.abs(data).max(),4))

if __name__=='__main__':
    for part in tape:
        space(part)
    gain=.91/np.max(np.abs(sum(tape)))
    save(Path('assets/cobre.wav'),tape[0]*gain)
    save(Path('assets/ferro.wav'),tape[1]*gain)
    Path('build').mkdir(exist_ok=True)
    save(Path('build/Linha de Cobre.wav'),sum(tape)*gain)

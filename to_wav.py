import sys

import av
import numpy as np
import wave


def main():
    src, dst = sys.argv[1], sys.argv[2]
    inp = av.open(src)
    s = inp.streams.audio[0]
    r = av.AudioResampler(format='s16', layout='mono', rate=44100)
    chunks = []
    for frame in inp.decode(s):
        for rf in r.resample(frame):
            chunks.append(rf.to_ndarray().reshape(-1))
    for rf in r.resample(None):
        chunks.append(rf.to_ndarray().reshape(-1))
    data = np.concatenate(chunks).astype('int16')
    w = wave.open(dst, 'wb')
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(44100)
    w.writeframes(data.tobytes())
    w.close()
    print('ok', len(data))


if __name__ == '__main__':
    main()

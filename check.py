import numpy as np
from listening import ListeningPose

p = ListeningPose()
x = np.random.default_rng(42).integers(0,256,(512,512,3),dtype=np.uint8)
assert p.frame(x,False) is x
for _ in range(75):
    y = p.frame(x,False)
assert y.shape == x.shape and y.dtype == x.dtype and not np.array_equal(x,y)
assert np.array_equal(y[0,:20],x[0,:20])
assert p.frame(x,True) is x and p.frame(x,False) is x
print('Idle moves, corners stay fixed, speech bypass and restart OK')

import cv2
import numpy as np

class ListeningPose:
    """Quiet posture changes for centered portrait crops. Never warp talking frames."""
    def __init__(self):
        self.elapsed=0
        y,x=np.mgrid[:512,:512].astype(np.float32)
        self.x,self.y=x,y
        fade=lambda a:np.clip(a,0,1)**2*(3-2*np.clip(a,0,1))
        self.head=fade((1.12-((x-256)/252)**2-((y-235)/312)**2)*2.5)
        self.shoulders=fade((y-320)/145)*fade((512-y)/45)*fade((255-abs(x-256))/60)

    def frame(self,rgb,speaking):
        if speaking:
            self.elapsed=0
            return rgb
        self.elapsed+=1
        t=self.elapsed/25
        if t<.4:return rgb
        # Slow, asymmetric inhalation. Keep eyes and mouth on a single rigid plane.
        ramp=min(1.,(t-.4)/1.6)
        phase=1.42*t+.31*np.sin(.83*t)
        lift=ramp*(np.sin(phase)-.16*np.sin(phase*2))
        dx=ramp*(2.4*np.sin(.75*t)+1.15*np.sin(1.27*t))
        dy=.95*lift+1.3*ramp*np.sin(.89*t)
        return cv2.remap(rgb,self.x-self.head*float(dx),self.y+self.head*float(dy)+self.shoulders*float(3.4*lift),cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT_101)

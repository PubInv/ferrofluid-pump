# Ferrofluid Pump

The [SCAD simulation studio](simulation/README.md) models the inlet and six
magnetic frames from `models/Pump_and_poles.scad` and includes an interactive
viewer, side videos and rebuild instructions.

## July 7th

Using Rob's pump with three electromagnets and one permanent magnet at priming, with a 10 amp power supply,
with a period of 300 ms and {0.0,0.4} interval timing, we measured 8 grams per minute, the best that we have yet.


## Previously

Ferrofluid pump with rotating water blobs and no moving parts

A video of best results:

[https://youtu.be/B2Wuy3dDc4E?si=2YtM-PyZvu_GHdCr](https://youtu.be/B2Wuy3dDc4E?si=2YtM-PyZvu_GHdCr)

# The Latest Version

Our latest multi-magnet version (which has not yet been tested) is here:

![IMG_1505](https://github.com/user-attachments/assets/cce7b0b2-d6c9-47ba-a0b3-8d73de1019ea)


![IMG_1504](https://github.com/user-attachments/assets/8403558e-b6e3-43df-9817-91d970247900)


# The Boat-Pump Idea

This idea seems to work:

<a href="https://youtube.com/shorts/PQ8AnhncvDY?feature=share" title="Boat Pump Example">
  <img width="296" height="523" alt="magnet switched on and off asking as pump" src="https://github.com/user-attachments/assets/f9c72341-a7ff-4743-8957-7ae648b7105f" />
</a>

[https://youtube.com/shorts/PQ8AnhncvDY?feature=share](https://youtube.com/shorts/PQ8AnhncvDY?feature=share)


As a prelude to the 7-circle pump described in the technical paper you can find in the "doc" directory here,
we are attempting to make a very, very simple, pump.
The images below represent our simple "pump" idea. 
We just raise a small bolus of fluid, and then drop it onto a ramp.
This performance of this pump is being worked out, but of course 
it is weak.
The "head" is just a few millimeters, and the flow has not yet been measured.
However, we think it is still important in that it is indeed a
pump with no moving parts.

![IMG_1333](https://github.com/user-attachments/assets/860a4d7c-b8ff-4089-81d4-ae22461d88ba)

We use a hot-melt glue to try to seal the "chamber" so that the fluid will flow down the ramp:

![IMG_1334](https://github.com/user-attachments/assets/c4396563-c2a8-4a19-95ea-13cd5dd594d2)

# Possible Reading

[https://www.researchgate.net/publication/245883107_Design_fabrication_and_testing_of_fixed-valve_micro-pumps](https://www.researchgate.net/publication/245883107_Design_fabrication_and_testing_of_fixed-valve_micro-pumps)

A closely related paper is:
article{ando2009ferrofluidic,
  title={Ferrofluidic pumps: a valuable implementation without moving parts},
  author={Ando, Bruno and Ascia, Alberto and Baglio, Salvatore and Pitrone, Nicola},
  journal={IEEE Transactions on Instrumentation and Measurement},
  volume={58},
  number={9},
  pages={3232--3237},
  year={2009},
  publisher={IEEE}
}





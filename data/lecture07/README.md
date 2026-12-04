# Lecture 7 detection still

The frame the detection notebook (`notebooks/lecture07/04-detection.pluto.jl`) and the detector
test run YOLOX on.

## Source

`dashcam_i10_trucks.jpg` is the 1280 × 720 rendition of
[File:Florida I10wb Rest Area 20122 cars trucks dashcam.jpg](https://commons.wikimedia.org/wiki/File:Florida_I10wb_Rest_Area_20122_cars_trucks_dashcam.jpg)
on Wikimedia Commons, by Michael Rivera (User:Mjrmtg), taken 2024-11-17 on Interstate 10
westbound in Baker County, Florida. Downloaded unchanged from
<https://upload.wikimedia.org/wikipedia/commons/thumb/3/38/Florida_I10wb_Rest_Area_20122_cars_trucks_dashcam.jpg/1280px-Florida_I10wb_Rest_Area_20122_cars_trucks_dashcam.jpg>;
SHA-256 8047aafddfc5aa51fce8b22d09e3c8d2e3c51f1079048b39a65e22d5a4ef7b5a.

License: [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/), public domain
dedication, as stated on the file page (checked 2026-12-04). No attribution is required; it is
given here so the frame can be traced.

## The model is not here

The YOLOX ONNX models (Megvii, Apache-2.0) are downloaded at use time from the official
[YOLOX 0.1.1rc0 release](https://github.com/Megvii-BaseDetection/YOLOX/releases/tag/0.1.1rc0)
into `$YOLOX_CACHE`, or `yolox/` in the first Julia depot, and checked against the SHA-256 pinned
in `notebooks/lecture07/detector.jl`. They are never committed.

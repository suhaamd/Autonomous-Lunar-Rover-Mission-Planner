(define (problem lunar-mission-3)
  (:domain lunar-extended)

  (:objects
    ;; Rovers and Landers
    rover1 rover2 - rover
    lander1 lander2 - lander

    ;; Locations (waypoints)
    waypoint1 waypoint2 waypoint3 waypoint4 waypoint5 waypoint6 - location

    ;; Data types
    image1 image2 scan1 scan2 - data

    ;; Samples
    sample1 sample2 - sample

    ;; Astronauts
    alice bob - astronaut

    ;; Lander areas
    docking-bay-1 control-room-1 - lander-area  ; Lander1 areas
    docking-bay-2 control-room-2 - lander-area  ; Lander2 areas
  )

  (:init
    ;; -------------------------------
    ;; Lander Positions (match Mission 2 initial setup)
    ;; -------------------------------
    (lander-at lander1 waypoint2)
    (lander-at lander2 waypoint4)     ; corrected to waypoint4 to match Mission 2

    ;; -------------------------------
    ;; Rover Assignments and Deployment
    ;; -------------------------------
    (assigned rover1 lander1)
    (deployed rover1)
    (at rover1 waypoint2)

    (assigned rover2 lander2)
    ;; rover2 initially NOT deployed

    ;; -------------------------------
    ;; Astronaut Setup (per spec)
    ;; -------------------------------
    (astronaut-assigned-to alice lander1)
    (astronaut-in alice lander1 docking-bay-1)   ; Alice initially in docking bay of lander1

    (astronaut-assigned-to bob lander2)
    (astronaut-in bob lander2 control-room-2)    ; Bob initially in control room of lander2

    ;; -------------------------------
    ;; Lander Area Definitions
    ;; -------------------------------
    ;; Lander1 areas
    (area-in-lander docking-bay-1 lander1)
    (area-in-lander control-room-1 lander1)
    (is-docking-bay docking-bay-1)
    (is-control-room control-room-1)

    ;; Lander2 areas
    (area-in-lander docking-bay-2 lander2)
    (area-in-lander control-room-2 lander2)
    (is-docking-bay docking-bay-2)
    (is-control-room control-room-2)

    ;; -------------------------------
    ;; Mark Data Types
    ;; -------------------------------
    (is-image-data image1)
    (is-image-data image2)
    (is-scan-data scan1)
    (is-scan-data scan2)

    ;; -------------------------------
    ;; Terrain Connectivity (Figure 3)
    ;; -------------------------------
    (connected waypoint1 waypoint2) (connected waypoint2 waypoint1)
    (connected waypoint2 waypoint3) (connected waypoint3 waypoint2)
    (connected waypoint3 waypoint5) (connected waypoint5 waypoint3)
    (connected waypoint5 waypoint6) (connected waypoint6 waypoint5)
    (connected waypoint6 waypoint4) (connected waypoint4 waypoint6)
    (connected waypoint4 waypoint2) (connected waypoint2 waypoint4)

    ;; -------------------------------
    ;; Features at Waypoints
    ;; -------------------------------
    (has-image-feature waypoint2)
    (has-image-feature waypoint3)
    (has-scan-feature waypoint4)
    (has-scan-feature waypoint6)
    (has-sample-feature waypoint1)
    (has-sample-feature waypoint5)
  )

  (:goal
    (and
      ;; Save an image at waypoint 3
      (transmitted rover1 image1)
      (collected-at image1 waypoint3)

      ;; Save an image at waypoint 2
      (transmitted rover1 image2)
      (collected-at image2 waypoint2)

      ;; Save a scan at waypoint 4
      (transmitted rover2 scan1)
      (collected-at scan1 waypoint4)

      ;; Save a scan at waypoint 6
      (transmitted rover1 scan2)
      (collected-at scan2 waypoint6)

      ;; Collect a sample from waypoint 5 and store at lander1
      (stored lander1 sample1)
      (collected-sample-at sample1 waypoint5)

      ;; Collect a sample from waypoint 1 and store at lander2
      (stored lander2 sample2)
      (collected-sample-at sample2 waypoint1)
    )
  )
)
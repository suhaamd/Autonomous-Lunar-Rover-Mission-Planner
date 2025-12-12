(define (problem mission2)
  (:domain lunar)
  (:objects
    wp1 wp2 wp3 wp4 wp5 wp6 - location ; Waypoints / lunar sites
    rover1 rover2 - rover ; Two rovers
    lander1 lander2 - lander ; Two landers
    data_img_wp3 data_img_wp2 data_scan_wp4 data_scan_wp6 - data ; Data objects
    sample_wp5 sample_wp1 - sample ; Samples to collect
  )
  (:init
    ;; Lander locations
    (lander-at lander1 wp2)
    (lander-at lander2 wp4)
    
    ;; Rover assignments
    (assigned rover1 lander1)
    (assigned rover2 lander2)
    
    ;; Rover1 is already deployed at wp2
    (deployed rover1)
    (at rover1 wp2)
    
    ;; Rover2 is NOT deployed yet
    
    ;; Connectivity (based on Figure 3)
    (connected wp1 wp2) (connected wp2 wp1)
    (connected wp2 wp3) (connected wp3 wp2)
    (connected wp2 wp4) (connected wp4 wp2)
    (connected wp3 wp5) (connected wp5 wp3)
    (connected wp4 wp6) (connected wp6 wp4)
    (connected wp5 wp6) (connected wp6 wp5)
    
    ;; Features at waypoints
    (has-image-feature wp3)
    (has-scan-feature wp4)
    (has-image-feature wp2)
    (has-scan-feature wp6)
    (has-sample-feature wp5)
    (has-sample-feature wp1)
    
    ;; Data types
    (is-image-data data_img_wp3)
    (is-image-data data_img_wp2)
    (is-scan-data data_scan_wp4)
    (is-scan-data data_scan_wp6)
    
    ;; Location bindings
    (data-loc data_img_wp3 wp3)
    (data-loc data_img_wp2 wp2)
    (data-loc data_scan_wp4 wp4)
    (data-loc data_scan_wp6 wp6)
    (sample-loc sample_wp5 wp5)
    (sample-loc sample_wp1 wp1)
  )
  
  (:goal (and
    (transmitted rover1 data_img_wp3) ; Send image from wp3
    (transmitted rover2 data_scan_wp4) ; Send scan from wp4
    (transmitted rover1 data_img_wp2) ; Send image from wp2
    (transmitted rover1 data_scan_wp6) ; Send scan from wp6
    (stored lander1 sample_wp5) ; Store sample from wp5
    (stored lander2 sample_wp1) ; Store sample from wp1
  ))
)
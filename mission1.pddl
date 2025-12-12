(define (problem mission1)
  (:domain lunar)
  (:objects
    wp1 wp2 wp3 wp4 wp5 - location ; Waypoints / lunar sites
    rover1 - rover ; Our rover
    lander1 - lander ; Base lander
    data_img data_scan - data ; Image and scan data types
    sample1 - sample ; Sample to collect
  )
  (:init
    ;; Lander and rover setup
    (lander-at lander1 wp1)
    (assigned rover1 lander1)
    
    ;; Connectivity (based on Figure 2)
    (connected wp1 wp2) (connected wp2 wp1)
    (connected wp2 wp3) (connected wp3 wp2)
    (connected wp1 wp4) (connected wp4 wp1)
    (connected wp4 wp3) (connected wp3 wp4)
    (connected wp1 wp5) (connected wp5 wp1)
    (connected wp5 wp3) (connected wp3 wp5)
    
    ;; Features at waypoints
    (has-image-feature wp5)
    (has-scan-feature wp3)
    (has-sample-feature wp1)
    
    ;; Data and sample types
    (is-image-data data_img)
    (is-scan-data data_scan)
    
    ;; Location bindings
    (data-loc data_img wp5)
    (data-loc data_scan wp3)
    (sample-loc sample1 wp1)
  )
  
  (:goal (and
    (transmitted rover1 data_img) ; Must send image data
    (transmitted rover1 data_scan) ; Must send scan data
    (stored lander1 sample1) ; Must store sample in lander
  ))
)
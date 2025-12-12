(define (domain lunar)
  (:requirements :strips :typing :negative-preconditions)

  (:types
    location
    rover
    lander
    data
    sample
    astronaut
    lander-area
  )

  (:predicates
    ;; Rover and Lander status
    (at ?r - rover ?l - location) ; rover position
    (connected ?l1 - location ?l2 - location) ; Path between locations
    (deployed ?r - rover) ; Rover deployed flag
    (assigned ?r - rover ?ld - lander) ; Rover linked to lander
    (lander-at ?ld - lander ?l - location) ; Lander position

    ;; Features at locations
    (has-image-feature ?l - location)
    (has-scan-feature ?l - location)
    (has-sample-feature ?l - location)

    ;; Data and sample location bindings
    (data-loc ?d - data ?l - location)
    (sample-loc ?s - sample ?l - location)

    ;; Data and sample type markers
    (is-image-data ?d - data)
    (is-scan-data ?d - data)

    ;; Data and sample status
    (has-data ?r - rover ?d - data)
    (holding-data ?r - rover)
    (transmitted ?r - rover ?d - data)
    (collected-at ?d - data ?l - location)
    (data-collected ?d - data)

    (has-sample ?r - rover ?s - sample)
    (stored ?ld - lander ?s - sample)
    (storing-sample ?ld - lander)
    (collected-sample-at ?s - sample ?l - location)
    (sample-collected ?s - sample)

    ;; Astronaut predicates (for Mission 3)
    (astronaut-at ?a - astronaut ?ld - lander ?la - lander-area)
    (astronaut-in-lander ?a - astronaut ?ld - lander)
    (is-control-room ?la - lander-area)
    (is-docking-bay ?la - lander-area)
    (area-in-lander ?la - lander-area ?ld - lander)
  )

  ;; Actions

  ;; Deploy a rover from its assigned lander
  (:action deploy
    :parameters (?r - rover ?ld - lander ?l - location)
    :precondition (and
      (assigned ?r ?ld)
      (lander-at ?ld ?l)
      (not (deployed ?r))
    )
    :effect (and
      (deployed ?r)
      (at ?r ?l)
    )
  )

  ;; Move rover between connected waypoints
  (:action move
    :parameters (?r - rover ?from - location ?to - location)
    :precondition (and
      (deployed ?r)
      (at ?r ?from)
      (connected ?from ?to)
    )
    :effect (and
      (not (at ?r ?from))
      (at ?r ?to)
    )
  )

  ;; Capture image data at a site with image feature
  (:action capture-image
    :parameters (?r - rover ?l - location ?d - data)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-image-feature ?l)
      (is-image-data ?d)
      (data-loc ?d ?l)
      (not (holding-data ?r))
      (not (data-collected ?d))
    )
    :effect (and
      (has-data ?r ?d)
      (holding-data ?r)
      (collected-at ?d ?l)
      (data-collected ?d)
    )
  )

  ;; Perform scan at a site with scan feature
  (:action perform-scan
    :parameters (?r - rover ?l - location ?d - data)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-scan-feature ?l)
      (is-scan-data ?d)
      (data-loc ?d ?l)
      (not (holding-data ?r))
      (not (data-collected ?d))
    )
    :effect (and
      (has-data ?r ?d)
      (holding-data ?r)
      (collected-at ?d ?l)
      (data-collected ?d)
    )
  )

  ;; Transmit data: rover can transmit from anywhere (wireless)
  (:action transmit-data
    :parameters (?r - rover ?ld - lander ?d - data ?l - location)
    :precondition (and
      (assigned ?r ?ld)
      (has-data ?r ?d)
      (holding-data ?r)
      (at ?r ?l)
    )
    :effect (and
      (transmitted ?r ?d)
      (not (has-data ?r ?d))
      (not (holding-data ?r))
    )
  )

  ;; Collect a physical sample from the location
  (:action collect-sample
    :parameters (?r - rover ?l - location ?s - sample)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-sample-feature ?l)
      (sample-loc ?s ?l)
      (not (has-sample ?r ?s))
      (not (sample-collected ?s))
    )
    :effect (and
      (has-sample ?r ?s)
      (collected-sample-at ?s ?l)
      (sample-collected ?s)
    )
  )

  ;; Store the collected sample back into lander
  (:action store-sample
    :parameters (?r - rover ?ld - lander ?s - sample ?l - location)
    :precondition (and
      (assigned ?r ?ld)
      (has-sample ?r ?s)
      (at ?r ?l)
      (lander-at ?ld ?l)
      (not (storing-sample ?ld))
    )
    :effect (and
      (stored ?ld ?s)
      (storing-sample ?ld)
      (not (has-sample ?r ?s))
    )
  )

  ;; Extension actions for Mission 3

  ;; Move astronaut between lander areas
  (:action move-astronaut
    :parameters (?a - astronaut ?ld - lander ?from - lander-area ?to - lander-area)
    :precondition (and
      (astronaut-at ?a ?ld ?from)
      (area-in-lander ?from ?ld)
      (area-in-lander ?to ?ld)
    )
    :effect (and
      (not (astronaut-at ?a ?ld ?from))
      (astronaut-at ?a ?ld ?to)
    )
  )

  ;; Deploy rover with astronaut present at docking bay
  (:action deploy-with-astronaut
    :parameters (?r - rover ?ld - lander ?l - location ?a - astronaut ?la - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (lander-at ?ld ?l)
      (not (deployed ?r))
      (astronaut-at ?a ?ld ?la)
      (is-docking-bay ?la)
      (astronaut-in-lander ?a ?ld)
    )
    :effect (and
      (deployed ?r)
      (at ?r ?l)
    )
  )

  ;; Transmit data while astronaut is in the control room
  (:action transmit-data-with-astronaut
    :parameters (?r - rover ?ld - lander ?d - data ?l - location ?a - astronaut ?la - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (has-data ?r ?d)
      (holding-data ?r)
      (at ?r ?l)
      (astronaut-at ?a ?ld ?la)
      (is-control-room ?la)
      (astronaut-in-lander ?a ?ld)
    )
    :effect (and
      (transmitted ?r ?d)
      (not (has-data ?r ?d))
      (not (holding-data ?r))
    )
  )

  ;; Collect sample with astronaut supervision
  (:action collect-sample-with-astronaut
    :parameters (?r - rover ?l - location ?s - sample ?ld - lander ?a - astronaut ?la - lander-area)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-sample-feature ?l)
      (sample-loc ?s ?l)
      (not (has-sample ?r ?s))
      (not (sample-collected ?s))
      (assigned ?r ?ld)
      (astronaut-at ?a ?ld ?la)
      (is-docking-bay ?la)
      (astronaut-in-lander ?a ?ld)
    )
    :effect (and
      (has-sample ?r ?s)
      (collected-sample-at ?s ?l)
      (sample-collected ?s)
    )
  )

  ;; Store sample with astronaut in docking bay
  (:action store-sample-with-astronaut
    :parameters (?r - rover ?ld - lander ?s - sample ?l - location ?a - astronaut ?la - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (has-sample ?r ?s)
      (at ?r ?l)
      (lander-at ?ld ?l)
      (not (storing-sample ?ld))
      (astronaut-at ?a ?ld ?la)
      (is-docking-bay ?la)
      (astronaut-in-lander ?a ?ld)
    )
    :effect (and
      (stored ?ld ?s)
      (storing-sample ?ld)
      (not (has-sample ?r ?s))
    )
  )
)
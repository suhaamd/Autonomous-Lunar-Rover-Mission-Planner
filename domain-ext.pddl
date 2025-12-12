(define (domain lunar-extended)
  (:requirements :strips :typing :negative-preconditions)

  ; ======================================================
  ; DOMAIN: Lunar Exploration Extended (With Astronauts)
  ; ======================================================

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
    (at ?r - rover ?l - location) ; Rover is at a specific waypoint
    (connected ?l1 - location ?l2 - location) ; Two waypoints are directly connected
    (deployed ?r - rover) ; Rover is deployed and operational
    (assigned ?r - rover ?ld - lander) ; Rover assigned to a lander
    (lander-at ?ld - lander ?l - location) ; Lander is at a waypoint

    ;; Astronaut management
    (astronaut-in ?a - astronaut ?ld - lander ?area - lander-area) ; Astronaut in specific area of lander
    (astronaut-assigned-to ?a - astronaut ?ld - lander) ; Astronaut assigned to lander
    (is-docking-bay ?area - lander-area) ; Area is docking bay
    (is-control-room ?area - lander-area) ; Area is control room
    (area-in-lander ?area - lander-area ?ld - lander) ; Area belongs to lander

    ;; Features
    (has-image-feature ?l - location)
    (has-scan-feature ?l - location)
    (has-sample-feature ?l - location)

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
  )

  ;; -------------------------------
  ;; ACTIONS
  ;; -------------------------------

  ;; Astronaut moves between lander areas
  (:action move-astronaut
    :parameters (?a - astronaut ?ld - lander ?from - lander-area ?to - lander-area)
    :precondition (and
      (astronaut-assigned-to ?a ?ld)
      (astronaut-in ?a ?ld ?from)
      (area-in-lander ?from ?ld)
      (area-in-lander ?to ?ld)
    )
    :effect (and
      (not (astronaut-in ?a ?ld ?from))
      (astronaut-in ?a ?ld ?to)
    )
  )

  ;; Deploy rover - requires astronaut in docking bay
  (:action deploy
    :parameters (?r - rover ?ld - lander ?l - location ?a - astronaut ?docking - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (lander-at ?ld ?l)
      (not (deployed ?r))
      (astronaut-assigned-to ?a ?ld)
      (astronaut-in ?a ?ld ?docking)
      (is-docking-bay ?docking)
      (area-in-lander ?docking ?ld)
    )
    :effect (and
      (deployed ?r)
      (at ?r ?l)
    )
  )

  ;; Move rover between connected locations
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

  ;; Capture image at waypoint
  (:action capture-image
    :parameters (?r - rover ?l - location ?d - data)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-image-feature ?l)
      (is-image-data ?d)
      (not (holding-data ?r))
      (not (has-data ?r ?d))
      (not (data-collected ?d))
    )
    :effect (and
      (has-data ?r ?d)
      (holding-data ?r)
      (collected-at ?d ?l)
      (data-collected ?d)
    )
  )

  ;; Perform scan
  (:action perform-scan
    :parameters (?r - rover ?l - location ?d - data)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-scan-feature ?l)
      (is-scan-data ?d)
      (not (holding-data ?r))
      (not (has-data ?r ?d))
      (not (data-collected ?d))
    )
    :effect (and
      (has-data ?r ?d)
      (holding-data ?r)
      (collected-at ?d ?l)
      (data-collected ?d)
    )
  )

  ;; Transmit data - now DOES NOT require rover to be in the same waypoint as the lander
  (:action transmit-data
    :parameters (?r - rover ?ld - lander ?d - data ?a - astronaut ?control - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (has-data ?r ?d)
      (holding-data ?r)
      (deployed ?r)
      (astronaut-assigned-to ?a ?ld)
      (astronaut-in ?a ?ld ?control)
      (is-control-room ?control)
      (area-in-lander ?control ?ld)
    )
    :effect (and
      (transmitted ?r ?d)
      (not (has-data ?r ?d))
      (not (holding-data ?r))
    )
  )

  ;; Collect sample - requires astronaut in docking bay of rover's assigned lander
  (:action collect-sample
    :parameters (?r - rover ?l - location ?s - sample ?ld - lander ?a - astronaut ?docking - lander-area)
    :precondition (and
      (deployed ?r)
      (at ?r ?l)
      (has-sample-feature ?l)
      (assigned ?r ?ld)
      (astronaut-assigned-to ?a ?ld)
      (astronaut-in ?a ?ld ?docking)
      (is-docking-bay ?docking)
      (area-in-lander ?docking ?ld)
      (not (has-sample ?r ?s))
      (not (sample-collected ?s))
    )
    :effect (and
      (has-sample ?r ?s)
      (collected-sample-at ?s ?l)
      (sample-collected ?s)
    )
  )

  ;; Store sample - requires astronaut in docking bay
  (:action store-sample
    :parameters (?r - rover ?ld - lander ?s - sample ?l - location ?a - astronaut ?docking - lander-area)
    :precondition (and
      (assigned ?r ?ld)
      (has-sample ?r ?s)
      (at ?r ?l)
      (lander-at ?ld ?l)
      (not (storing-sample ?ld))
      (astronaut-assigned-to ?a ?ld)
      (astronaut-in ?a ?ld ?docking)
      (is-docking-bay ?docking)
      (area-in-lander ?docking ?ld)
    )
    :effect (and
      (stored ?ld ?s)
      (storing-sample ?ld)
      (not (has-sample ?r ?s))
    )
  )
)

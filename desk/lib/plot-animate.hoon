::  plot-animate: animation frames, and the play button and frame slider
::  that drive them (Plotly.NET's frames are a plain list, animated by
::  plotly.js; its UpdateMenu and Slider helpers are the controls)
::
::    A frame is a name and the traces it shows; the chart's frames play
::    in order from the play button or the slider. The animation options
::    are plotly.js's: a frame's duration and redraw, and the transition
::    between frames, with its duration and easing. The controls are
::    layout attributes, so they go on with +with-update-menu and
::    +with-slider, which replace nothing by default. Frame traces are
::    drawn as given; the ship's statistics pass does not complete them.
::
::  Example:
::    =/  f1  (frame-of 'a' ~[(scatter:lib x1 y1 ~[%markers] ~)])
::    =/  f2  (frame-of 'b' ~[(scatter:lib x2 y2 ~[%markers] ~)])
::    %+  pipe:lib  (scatter:lib x1 y1 ~[%markers] ~)
::    :~  (with-frames:lib ~[f1 f2])
::        (with-update-menu:lib (play-button:lib ~['a' 'b'] 500))
::        (with-slider:lib (frame-slider:lib ~['a' 'b'] 500))
::    ==
::
/-  plot
/+  *plot-composite
|%
+|  %frames
::
++  frame-of
  ::  a frame: its name and the traces it shows
  ::
  |=  [name=@t data=(list trace:plot)]
  ^-  frame:plot
  ~[[%name name] [%data data]]
::
++  with-frames
  ::  the chart's frames, after any it has
  ::
  |=  fs=(list frame:plot)
  ^-  transform:plot
  |=(c=chart:plot c(frames (weld frames.c fs)))
::
++  animation
  ::  the options of an animated step: the frame's duration and redraw,
  ::  and the transition to it, as plotly.js's `animate` takes them
  ::
  |=  [duration=@ud easing=@t]
  ^-  json
  =,  enjs:format
  %-  pairs
  :~  frame+(pairs ~[duration+(numb duration) redraw+b+&])
      transition+(pairs ~[duration+(numb duration) easing+s+easing])
      mode+s+'immediate'
  ==
::
++  frame-names
  ::  the names a step plays, as plotly.js's `animate` takes them
  ::
  |=  names=(list @t)
  ^-  json
  [%a (turn names |=(n=@t `json`[%s n]))]
::
+|  %controls
::
++  play-button
  ::  an update menu with a Play and a Pause button, animating the named
  ::  frames at the given duration, from the start of the chart
  ::
  |=  [names=(list @t) duration=@ud]
  ^-  update-menu:plot
  =,  enjs:format
  =/  start=json  [%a ~[(frame-names names) (animation duration 'linear')]]
  =/  stop=json
    [%a ~[~ (animation 0 'linear')]]
  ;;  update-menu:plot
  :~  [%type %buttons]
      [%direction %left]
      [%x .~0.1]
      [%y .~0]
      [%x-anchor %left]
      [%y-anchor %top]
      :-  %buttons
      :~  :~  [%label 'Play']
              [%method %animate]
              [%args start]
          ==
          :~  [%label 'Pause']
              [%method %animate]
              [%args stop]
          ==
      ==
  ==
::
++  frame-slider
  ::  a slider with a step for each named frame, animating to it
  ::
  |=  [names=(list @t) duration=@ud]
  ^-  slider:plot
  =/  opts=json  (animation duration 'linear')
  =/  steps=(list slider-step:plot)
    %+  turn  names
    |=  n=@t
    ^-  slider-step:plot
    ;;  slider-step:plot
    :~  [%label n]
        [%method %animate]
        [%args [%a ~[(frame-names ~[n]) opts]]]
        [%name n]
    ==
  ;;  slider:plot
  :~  [%active .~0]
      [%x .~0.1]
      [%y .~0]
      [%len .~0.9]
      [%x-anchor %left]
      [%y-anchor %top]
      [%steps steps]
  ==
--

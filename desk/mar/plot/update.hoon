::  plot-update: %plot's facts and scry results, as nouns or JSON
::
::    JSON: {type, …} per update; see lib/plot-named.hoon +update-json.
::
/-  plot
/+  named=plot-named
|_  =update:plot
++  grad  %noun
++  grow
  |%
  ++  noun  update
  ++  json  (update-json:named update)
  --
++  grab
  |%
  ++  noun  update:plot
  --
--

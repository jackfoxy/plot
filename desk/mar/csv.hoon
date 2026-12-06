::  csv: comma-separated files; a document reads the text as a table
::
=,  format
=,  mimes:html
|_  dat=@t
++  grow
  |%
  ++  txt  (to-wain dat)
  ++  mime  [/text/csv (as-octs dat)]
  --
++  grab
  |%
  ++  txt  |=(w=wain (of-wain w))
  ++  mime  |=([p=mite q=octs] q.q)
  ++  noun  @t
  --
++  grad  %mime
--

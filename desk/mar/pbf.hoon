::  pbf: protocol buffer files, such as map glyph ranges; kept as octs,
::  since an atom would drop trailing zero bytes
::
|_  dat=octs
++  grow
  |%
  ++  mime  [/application/x-protobuf dat]
  --
++  grab
  |%
  ++  mime  |=([p=mite q=octs] q)
  ++  noun  octs
  --
++  grad  %mime
--

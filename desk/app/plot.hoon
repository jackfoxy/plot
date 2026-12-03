::  Plot: authenticated urui shell; chart operations are not implemented.
::
/-  urui, plot
/+  default-agent, dbug, server
/+  web=plot-web
/+  uhttp=urui-http
/*  ace-core    %js   /web/ace/ace/js
/*  ace-light   %js   /web/ace/theme-github/js
/*  ace-dark    %js   /web/ace/theme-monokai/js
/*  ace-beaut   %js   /web/ace/ext-beautify/js
/*  ace-prompt  %js   /web/ace/ext-prompt/js
/*  ace-search  %js   /web/ace/ext-searchbox/js
/*  ace-sets    %js   /web/ace/ext-settings-menu/js
/*  ace-vim     %js   /web/ace/keybinding-vim/js
/*  ace-lic     %txt  /web/ace/license/txt
/*  docs-toc    %toc  /doc/toc
|%
+$  card  card:agent:gall
::
++  respond
  |=  [eyre-id=@ta status=@ud content-type=@t body=@t]
  ^-  (list card)
  %+  give-simple-payload:app:server  eyre-id
  ^-  simple-payload:http
  [[status ~[['content-type' content-type]]] `(as-octt:mimes:html (trip body))]
::
++  assets
  ::  Static browser assets served under the application prefix.
  |=  our=@p
  ^-  (list [suffix=@t asset=asset:uhttp])
  =/  js=@t  'text/javascript; charset=utf-8'
  =/  text=@t  'text/plain; charset=utf-8'
  ::  not `html`: that face would shadow zuse's +html below
  =/  page=@t  page:web
  %+  turn
    :~  ['' 'text/html; charset=utf-8' page]
        ['/' 'text/html; charset=utf-8' page]
        ['/app.js' js javascript:web]
        ['/app.css' 'text/css; charset=utf-8' css:web]
        ['/doc.toc' text docs-toc]
        ['/ace/ace.js' js ace-core]
        ['/ace/config.js' js ace-config-js:web]
        ['/ace/theme-github.js' js ace-light]
        ['/ace/theme-monokai.js' js ace-dark]
        ['/ace/ext-beautify.js' js ace-beaut]
        ['/ace/ext-prompt.js' js ace-prompt]
        ['/ace/ext-searchbox.js' js ace-search]
        ['/ace/ext-settings_menu.js' js ace-sets]
        ['/ace/keybinding-vim.js' js ace-vim]
        ['/ace/license.txt' text (of-wain:format ace-lic)]
    ==
  |=  [suffix=@t content-type=@t body=@t]
  [suffix content-type (as-octs:mimes:html body)]
--
%-  agent:dbug
=|  state:plot
=*  state  -
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init
  ^-  (quip card _this)
  :_  this
  :~  [%pass /eyre/connect %arvo %e %connect `/apps/plot dap.bowl]
  ==
::
++  on-save
  ^-  vase
  !>(state)
::
++  on-load
  ::  Unversioned: keep the old state when it still fits, else start empty.
  ::
  |=  old-vase=vase
  ^-  (quip card _this)
  =/  old=(unit state:plot)  (mole |.(!<(state:plot old-vase)))
  :_  this(state (fall old *state:plot))
  :~  [%pass /eyre/connect %arvo %e %connect `/apps/plot dap.bowl]
  ==
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  |^
  ?.  =(%handle-http-request mark)
    (on-poke:default mark vase)
  (handle-http !<([@ta inbound-request:eyre] vase))
  ::
  ++  handle-http
    |=  [eyre-id=@ta req=inbound-request:eyre]
    ^-  (quip card _this)
    ?>  =(src.bowl our.bowl)
    =/  raw-url=tape  (trip url.request.req)
    =/  query=(unit @ud)  (find "?" raw-url)
    =/  url=tape  ?~(query raw-url (scag u.query raw-url))
    =/  method  method.request.req
    ?.  authenticated.req
      :_  this
      (respond eyre-id 403 'text/plain; charset=utf-8' 'forbidden')
    ?:  =(method %'GET')
      =/  routes  (assets our.bowl)
      =/  asset  (asset-route:uhttp '/apps/plot' (crip url) routes)
      ?~  asset
        :_  this
        (respond eyre-id 404 'text/plain; charset=utf-8' 'not found')
      :_  this
      %+  give-simple-payload:app:server  eyre-id
      (respond:uhttp 200 u.asset)
    :_  this
    (respond eyre-id 404 'text/plain; charset=utf-8' 'not found')
  --
::
++  on-watch
  |=  =path
  ^-  (quip card _this)
  ?:  ?=([%http-response *] path)  `this
  (on-watch:default path)
::
++  on-arvo
  |=  [=wire =sign-arvo]
  ^-  (quip card _this)
  ?:  ?=([%eyre %connect *] wire)  `this
  (on-arvo:default wire sign-arvo)
::
++  on-peek   on-peek:default
++  on-leave  on-leave:default
++  on-agent  on-agent:default
++  on-fail   on-fail:default
--

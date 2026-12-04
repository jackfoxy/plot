::  %plot-web: Sail and HTTP boundary for Plot; owns /apps/plot.
::
::    Static assets go out through Eyre's response cache with auth
::    required, set again on every load. doc.toc is answered here so it
::    carries the docs hash. %plot binds no routes.
::
/+  default-agent, dbug, server
/+  web=plot-web, ace-hoon=plot-ace-hoon, uhttp=urui-http
/*  ace-core    %js   /web/ace/ace/js
/*  ace-light   %js   /web/ace/theme-github/js
/*  ace-dark    %js   /web/ace/theme-monokai/js
/*  ace-beaut   %js   /web/ace/ext-beautify/js
/*  ace-prompt  %js   /web/ace/ext-prompt/js
/*  ace-search  %js   /web/ace/ext-searchbox/js
/*  ace-sets    %js   /web/ace/ext-settings-menu/js
/*  ace-vim     %js   /web/ace/keybinding-vim/js
/*  ace-lic     %txt  /web/ace/license/txt
/*  plotly-js   %js   /web/plotly/plotly/js
/*  plotly-lic  %txt  /web/plotly/license/txt
/*  docs-toc    %toc  /doc/toc
|%
+$  card  card:agent:gall
::
++  base  '/apps/plot'
::
++  text  'text/plain; charset=utf-8'
::
++  respond
  |=  [eyre-id=@ta status=@ud body=@t]
  ^-  (list card)
  %+  give-simple-payload:app:server  eyre-id
  (respond:uhttp status text (as-octs:mimes:html body))
::
++  assets
  ::  Static browser assets, by suffix under +base; all are cached.
  ::
  ^-  (list [suffix=@t =asset:uhttp])
  =/  js=@t  'text/javascript; charset=utf-8'
  ::  not `html`: that face would shadow zuse's +html below
  =/  page=@t  page:web
  %+  turn
    :~  ['' 'text/html; charset=utf-8' page]
        ['/' 'text/html; charset=utf-8' page]
        ['/app.js' js javascript:web]
        ['/app.css' 'text/css; charset=utf-8' css:web]
        ['/plotly.js' js plotly-js]
        ['/plotly-license.txt' text (of-wain:format plotly-lic)]
        ['/ace/ace.js' js ace-core]
        ['/ace/config.js' js ace-config-js:web]
        ['/ace/mode-hoon.js' js mode-js:ace-hoon]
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
::
++  cache
  ::  One Eyre cache entry per asset, served without poking the agent
  ::
  ^-  (list card)
  %+  turn  assets
  |=  [suffix=@t =asset:uhttp]
  ^-  card
  =/  entry=cache-entry:eyre  [& %payload (respond:uhttp 200 asset)]
  [%pass /eyre/cache %arvo %e %set-response (cat 3 base suffix) `entry]
--
%-  agent:dbug
^-  agent:gall
|_  =bowl:gall
+*  this     .
    default  ~(. (default-agent this %n) bowl)
::
++  on-init
  ^-  (quip card _this)
  :_  this
  [[%pass /eyre/connect %arvo %e %connect `/apps/plot dap.bowl] cache]
::
++  on-save  !>(~)
::
++  on-load
  ::  Stateless: rebind and refresh the cached assets.
  ::
  |=  old=vase
  ^-  (quip card _this)
  on-init
::
++  on-poke
  |=  [=mark =vase]
  ^-  (quip card _this)
  ?.  =(%handle-http-request mark)
    (on-poke:default mark vase)
  =+  !<([eyre-id=@ta req=inbound-request:eyre] vase)
  ::  unauthenticated requests arrive from a guest identity, not our
  ?.  &(authenticated.req =(src.bowl our.bowl))
    [(respond eyre-id 403 'forbidden') this]
  ?.  =(%'GET' method.request.req)
    [(respond eyre-id 404 'not found') this]
  =/  raw=tape  (trip url.request.req)
  =/  query=(unit @ud)  (find "?" raw)
  =/  url=@t  (crip ?~(query raw (scag u.query raw)))
  ?:  =((cat 3 base '/doc.toc') url)
    =/  payload  (respond:uhttp 200 text (as-octs:mimes:html docs-toc))
    =/  hash  (mole |.(.^(@uvI %cz (en-beam byk.bowl /doc))))
    :_  this
    %+  give-simple-payload:app:server  eyre-id
    (docs-versioned:uhttp payload hash)
  ::  Cache misses (a query string, or before the cache is set) land here.
  =/  asset  (asset-route:uhttp base url assets)
  ?~  asset
    [(respond eyre-id 404 'not found') this]
  :_  this
  (give-simple-payload:app:server eyre-id (respond:uhttp 200 u.asset))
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
  ?.  ?=([%eyre *] wire)  (on-arvo:default wire sign-arvo)
  ?.  ?=([%eyre %bound %.n *] sign-arvo)  `this
  %-  (slog leaf+"plot-web: {(trip base)} is bound by another agent" ~)
  `this
::
++  on-peek   on-peek:default
++  on-leave  on-leave:default
++  on-agent  on-agent:default
++  on-fail   on-fail:default
--

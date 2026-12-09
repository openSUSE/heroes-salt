{%- from 'common/haproxy/macros.jinja' import berghain_acls, berghain_use_backend %}

haproxy:
  frontends:
    http:
      acls:
        - internal_clients src 2a07:de40:b27e::/48  # PRG2
        - src_suse_office src 2a01:4a0:11::2/128  # NUE2
        - src_suse_office src 81.95.8.245/32      # NUE2
        {%- for host in [
              'matrix',
            ]
        %}
        - src_limit_exclude src {{ salt['os_pillar.get_host_ip6'](host, True) }}/128
        {%- endfor %}
        - no_x-frame-option var(txn.host) -m str chat.opensuse.org
        - no_x-frame-option var(txn.host) -m str dimension.opensuse.org
        - no_x-frame-option var(txn.host) -m str etherpad.opensuse.org
        - no_x-frame-option var(txn.host) -m str metrics.opensuse.org

        - cookie_ipsilon_username_missing req.cook_cnt(ipsilon_default_username) eq 0

        {%- for country in [
              'CN', 'HK',
        ] %}
        - difficult_country var(sess.country) -m str {{ country }}
        {%- endfor %}

        - odd_clients            req.hdr_cnt(Accept-Language) 0

        - path_api               path        /api
        - path_apiphp            path        /api.php
        - path_doc_libzypp_head  path_beg    /projects/libzypp/HEAD/
        - path_dot_scm           path_beg    /.git/
        - path_dot_scm           path_beg    /.svn/
        - path_dot_scm           path_beg    /.bzr/
        - path_ebooks            path_beg    /ebooks
        - path_favicon           path        /favicon.ico
        - path_grafana_login     path        /grafana/login
        - path_grafana           path_beg    /grafana/
        - path_hyperkitty_api    path_beg    /archives/api/
        - path_hyperkitty_export path_reg    ^/archives/list/commit@lists.opensuse.org/export/commit@lists.opensuse.org-.+\.mbox\.gz$
        - path_hyperkitty_feed   path_end    /feed /feed/
        - path_indexphp          path_beg    /index.php
        - path_legacy_auth          path     /ICSLogin/auth-up
        - path_legacy_auth          path     /users/ichain_sign_in
        - path_legacy_auth_callback path     /outpost.goauthentik.io/callback
        - path_legacy_auth_logout   path     /cmd/ICSLogout/
        - path_legacy_auth_logout   path     /users/ichain_sign_out
        - path_legacy_auth_register path     /users/ichain_registration/ichain_sign_up
        - path_legacy_auth_signout  path     /forward-auth/opensuse/sign_out
        - path_legacy_auth_start    path     /forward-auth/opensuse/start
        - path_lnt_graph         path_end    /graph
        - path_matomo            path        /matomo/index.php
        - path_matrix_block      path_beg    /_matrix/federation/v2/invite
        - path_matrix_client     path_beg    /.well-known/matrix/client
        - path_matrix_federation path_beg    /.well-known/matrix/server
        - path_meetings          path_beg    /meetings
        - path_metrics           path        /metrics
        - path_openid            path_beg    -i /openid
        - path_openid            path_beg    -i /common/app/
        - path_openid            path_beg    -i /openid-ldap
        - path_openid            path_beg    -i /idp
        - path_piwik             path        /piwik/index.php
        - path_rails             path        /rails
        - path_redmine_gantt     path        /issues/gantt
        - path_redmine_gantt     path_reg    ^/projects/.*/issues/gantt$
        - path_redmine_gantt_pdf path        /issues/gantt.pdf
        - path_redmine_gantt_pdf path_reg    ^/projects/.*/issues/gantt\.pdf$
        - path_redmine_gantt_png path        /issues/gantt.png
        - path_redmine_gantt_png path_reg    ^/projects/.*/issues/gantt\.png$
        - path_redmine_git       path_reg    ^/projects/.*/repository/.*/
        - path_relnotes          path_beg    /release-notes/
        - path_robots            path        /robots.txt
        - path_security          path_end    /.well-known/security.txt
        - path_searchpage        path_beg    -i /searchPage
        - path_slash             path         /

        - suffix_asp             path_end    .asp
        - suffix_asp             path_end    .aspx
        - suffix_atom            path_end    .atom
        - suffix_env             path_end    .env
        - suffix_json            path_end    .json
        - suffix_php             path_end    .php
        - suffix_xml             path_end    .xml

        - host_beans        hdr(host)   -i beans.opensuse.org
        - host_calendar     hdr(host)   -i calendar.opensuse.org
        {%- for host_chat in ['chat', 'dimension', 'webhook'] %}
        - host_chat         hdr(host)   -i {{ host_chat }}.opensuse.org
        {%- endfor %}
        - host_ci           hdr(host)   -i ci.opensuse.org
        - host_code_dev     hdr(host)   -i code-dev.opensuse.org
        - host_community    hdr(host)   -i community.opensuse.org
        - host_community2   hdr(host)   -i factory-dashboard.opensuse.org
        - host_conncheck    hdr(host)   -i conncheck.opensuse.org
        - host_contribute   hdr(host)   -i contribute.opensuse.org
        - host_counter      hdr_reg(host) -i count(er|down)\.opensuse\.org
        - host_doc          hdr(host)   -i doc.opensuse.org
        - host_elections    hdr(host)   -i elections.opensuse.org
        - host_etherpad     hdr(host)   -i etherpad.opensuse.org
        - host_events       hdr(host)   -i events.opensuse.org
        - host_deadservice  hdr(host)   -i code.opensuse.org
        - host_deadservice  hdr(host)   -i connect.opensuse.org
        - host_deadservice  hdr(host)   -i debuginfod.opensuse.org
        - host_deadservice  hdr(host)   -i ev.opensuse.org
        - host_deadservice  hdr(host)   -i fate.opensuse.org
        - host_deadservice  hdr(host)   -i features.opensuse.org
        - host_deadservice  hdr_reg(host) -i (idea|ideas).opensuse.org
        - host_deadservice  hdr(host)   -i hellocf.opensuse.org
        - host_deadservice  hdr(host)   -i moodle.opensuse.org
        - host_deadservice  hdr(host)   -i pages.opensuse.org
        - host_deadservice  hdr(host)   -i releases.opensuse.org
        - host_deadservice  hdr(host)   -i svn.opensuse.org
        - host_deadservice  hdr(host)   -i users.opensuse.org
        - host_forums       hdr(host)   -i forums.opensuse.org
        - host_gcc          hdr(host)   -i gcc.opensuse.org
        - host_get_o_o      hdr(host)   -i get.opensuse.org
        - host_hackweek     hdr(host)   -i hackweek.opensuse.org
        - host_ip           hdr(host)   ip.opensuse.org
        {%- for host_jekyll in ['101', 'planet', 'news', 'news-test', 'search-test', 'search', 'security', 'universe', 'yast'] %}
        - host_jekyll       hdr(host)   -i {{ host_jekyll }}.opensuse.org
        {%- endfor %}
        - host_kubic        hdr(host)   -i kubic.opensuse.org
        - host_kudos        hdr(host)   -i kudos.opensuse.org
        - host_limesurvey   hdr(host)   -i survey.opensuse.org
        - host_lists_uyuni_project hdr(host) -i lists.uyuni-project.org
        - host_lnt          hdr(host)   -i lnt.opensuse.org
        - host_mailman3     hdr(host)   -i lists.opensuse.org
        - host_mainpage     hdr(host)   -i opensuse.org
        - host_manpages     hdr(host)   -i manpages.opensuse.org
        - host_matrix       hdr(host)   -i matrix.opensuse.org
        {%- for wiki in [
              'cn', 'cs', 'de', 'el', 'en', 'en-test', 'es', 'files', 'fr', 'hu', 'it', 'ja', 'languages',
              'nl', 'old-en', 'old-de', 'pl', 'pt', 'ru', 'sv', 'tr', 'zh', 'zh-tw',
            ]
        %}
        - host_mediawiki    hdr(host)    {{ wiki }}.opensuse.org
        {%- endfor %}
        - host_metrics      hdr(host)   -i metrics.opensuse.org
        - host_microos      hdr(host)   -i microos.opensuse.org
        - host_minio        hdr(host)   -i s3.opensuse-project.net
        - host_monitor      hdr(host)   -i monitor.opensuse.org
        - host_obsreview    hdr(host)   -i obs-reviewlab.opensuse.org
        - host_opi_proxy    hdr(host)   -i opi-proxy.opensuse.org
        - host_osc_collab   hdr(host)   -i osc-collab.opensuse.org
        - host_osc_collab   hdr(host)   -i osc-collab-test.opensuse.org
        - host_paste        hdr(host)   -i paste.opensuse.org
        - host_paste_test   hdr(host)   -i paste-test.opensuse.org
        - host_pmya         hdr(host)   -i pmya.opensuse.org
        - host_quiz         hdr(host)   -i quiz.opensuse.org
        - host_quiz         hdr_end(host) -i .quiz.opensuse.org
        - host_redmine      hdr(host)   -i progress.opensuse.org
        - host_rpmlint      hdr(host)   -i rpmlint.opensuse.org
        - host_static_o_o   hdr(host)   -i static.opensuse.org
        {%- for host_static in ['fontinfo', 'html5test', 'lizards', 'mirrors', 'oom', 'people', 'shop', 'studioexpress'] %}
        - host_staticpages  hdr(host)   -i {{ host_static }}.opensuse.org
        {%- endfor %}
        - host_tsp          hdr(host)   -i tsp.opensuse.org
        - host_www            hdr(host)   -i www.opensuse.org
        - host_www_test       hdr(host)   -i www-test.opensuse.org

        # grouped hosts
        - host_legacy_auth  var(req.legacy_auth) -m bool true

        # hostnames only used for domain-level redirects
        - host_redirect_apparmor   hdr(host)     -i apparmor.opensuse.org
        - host_redirect_bar        hdr(host)     -i bar.opensuse.org
        - host_redirect_bar        hdr(host)     -i opensuse.bar www.opensuse.bar
        - host_redirect_board      hdr(host)     -i board.opensuse.org
        - host_redirect_bugs       hdr(host)     -i bugs.opensuse.org
        - host_redirect_coc        hdr(host)     -i coc.opensuse.org
        - host_redirect_doc        hdr_reg(host) -i (docs|activedoc|www\.activedoc|rtfm).opensuse.org
        - host_redirect_education  hdr(host)     -i education.opensuse.org
        - host_redirect_events     hdr(host)     -i conference.opensuse.org
        - host_redirect_events     hdr(host)     -i events-test.opensuse.org
        - host_redirect_events     hdr(host)     -i party.opensuse.org
        - host_redirect_events     hdr(host)     -i summit.opensuse.org
        - host_redirect_git        hdr(host)     -i git.opensuse.org
        - host_redirect_help       hdr(host)     -i help.opensuse.org
        - host_redirect_ignite     hdr(host)     -i ignite-stage.opensuse.org
        - host_redirect_ignite     hdr(host)     -i ignite.opensuse.org
        - host_redirect_license    hdr(host)     -i license.opensuse.org
        - host_redirect_man        hdr(host)     -i man.opensuse.org
        - host_redirect_susestudio hdr_reg(host) -i (.*\.)?susestudio.com
        - host_redirect_tube       hdr(host)     -i tube.opensuse.org
        - host_redirect_upgrade    hdr(host)     -i upgrade.opensuse.org
        - host_redirect_wiki       hdr(host)     -i wiki.opensuse.org
        - host_redirect_wiki_de    hdr(host)     -i dewiki.opensuse.org
        - host_redirect_wiki_gone  hdr(host)     -i fi.opensuse.org
        - host_redirect_wiki_gone  hdr(host)     -i is.opensuse.org
        - host_redirect_wiki_gone  hdr(host)     -i vi.opensuse.org

        # temporary
        - host_mirrorcache_us      hdr(host)     -i mirrorcache-us.opensuse.org
        - host_provo_mirror        hdr(host)     -i provo-mirror.opensuse.org

        - sni_matrix               ssl_fc_sni    matrix.opensuse.org

        - param_matomo_module_loginoidc  urlp(module)  LoginOIDC
        - param_matomo_action_signin     urlp(action)  signin

        - param_mw_feed          urlp(feed)                   atom
        - param_mw_hide          urlp(hideanons)              -m found
        - param_mw_hide          urlp(hidebots)               -m found
        - param_mw_hide          urlp(hidecategorization)     -m found
        - param_mw_hide          urlp(hideminor)              -m found
        - param_mw_hide          urlp(hidemyself)             -m found
        - param_mw_limit         urlp(limit)                  -m found

        - param_mw_high_limit    urlp(limit)                  -m int eq 0
        - param_mw_high_limit    urlp(limit)                  -m int gt 99
        - param_mw_high_limit    urlp(limit)                  -m len 0

        - param_mw_days_from     urlp(days)                   -m int gt 0
        - param_mw_days_from     urlp(from)                   -m int gt 0

        - referer_opensuse         req.hdr(Referer) -m reg ^https://[^/]+\.opensuse\.org/
        - referer_legacy_auth      req.hdr(Referer) -m end /ICSLogin/auth-up

      default_backend: redirect_www_o_o
      use_backends:
        {#- host_ ACLs to enable POW challenge protection for, excluding paths commonly needed by legitimate scripts #}
        {{ berghain_use_backend({
              'rate_req_300': '!src_limit_exclude !host_static_o_o',
              'rate_con_300': '!src_limit_exclude !host_static_o_o',
              'events': '!path_api !suffix_xml',
              'hackweek':  '!path_rails',
              'mediawiki': '!param_mw_feed !path_apiphp',
              'mailman3': '!path_hyperkitty_api !path_hyperkitty_feed',
              'redmine': '!suffix_atom !suffix_json !suffix_xml',
              'tsp': '',
        }) }}

        # special paths with common handling for all hosts
        - error_403           if path_dot_scm
        - matrix-client       if path_matrix_client
        - matrix-federation   if path_matrix_federation
        - security_txt        if path_security

        # path-specific rules
        - error_403       if host_mailman3 path_hyperkitty_export
        - error_403       if host_matrix path_matrix_block
        - error_403       if sni_matrix path_matrix_block
        - internal        if host_forums path_metrics !internal_clients
        - internal        if host_monitor path_grafana_login !internal_clients
        - internal        if host_beans path_matomo param_matomo_module_loginoidc param_matomo_action_signin !internal_clients
        - internal        if host_beans path_piwik param_matomo_module_loginoidc param_matomo_action_signin !internal_clients
        - internal        if host_paste_test !internal_clients
        - suseid          if host_legacy_auth path_legacy_auth_callback
        - suseid          if host_legacy_auth path_legacy_auth_signout
        - suseid          if host_legacy_auth path_legacy_auth_start
        - jekyll          if host_monitor path_slash
        - lists_robots_txt if host_mailman3 path_robots
        - monitor_grafana if host_monitor path_grafana
        - pinot           if host_doc path_relnotes
        - www_openid_ldap if host_www path_openid

        # rules only depending on host_*
        - calendar        if host_calendar
        - code-dev        if host_code_dev
        - conncheck       if host_conncheck
        - community       if host_doc
        - community2      if host_community2
        - dale            if host_events
        - deadservices    if host_deadservice
        - elections       if host_elections
        - etherpad        if host_etherpad
        - forums          if host_forums
        - gccstats        if host_gcc
        - hackweek        if host_hackweek
        - ip              if host_ip
        - jekyll          if host_jekyll || host_www || host_www_test || host_get_o_o
        - kubic           if host_kubic
        - kubic           if host_microos
        - kudos_prod      if host_kudos
        - limesurvey      if host_limesurvey
        - lnt             if host_lnt
        - mailman3        if host_mailman3
        - maintenance     if host_ci
        - man             if host_manpages
        - matomo          if host_beans
        - matrix          if host_chat || host_matrix || sni_matrix
        - metricsioo      if host_metrics
        - minio           if host_minio
        - monitor         if host_monitor
        - obsreview       if host_obsreview
        - opi_proxy       if host_opi_proxy
        - osc_collab      if host_osc_collab
        - paste           if host_paste || host_paste_test
        - pinot           if host_contribute
        - pinot           if host_counter
        - pinot           if host_pmya
        - quiz            if host_quiz
        - redmine         if host_redmine
        - riesling        if host_mediawiki
        - rpmlint         if host_rpmlint
        - staticpages     if host_community path_ebooks
        - staticpages     if host_community path_meetings
        - staticpages     if host_staticpages || host_static_o_o
        - tsp             if host_tsp

        # temporary
        - maintenance     if host_mirrorcache_us
        - maintenance     if host_provo_mirror

      redirects:
        - scheme https code 301                                              if !is_ssl !host_get_o_o !host_conncheck !host_ip
        - code 301 location https://search.opensuse.org                      if host_www path_searchpage
        - code 301 location https://static.opensuse.org/favicon.ico code 302 if path_favicon host_mailman3
        - code 301 location https://static.opensuse.org/favicon.ico code 302 if path_favicon host_staticpages
        - code 301 location https://static.opensuse.org/favicon.ico code 302 if path_favicon host_www
        - code 301 prefix   https://www.opensuse.org                         if host_mainpage !path_matrix_client !path_matrix_federation

        # redirects with host_redirect_*-only condition
        - code 301 location https://gitlab.com/apparmor/apparmor/wikis/home  if host_redirect_apparmor
        - code 302 location https://meet.opensuse.org/bar                    if host_redirect_bar
        - code 301 location https://progress.opensuse.org/projects/opensuse-board if host_redirect_board
        - code 301 location https://en.opensuse.org/openSUSE:Submitting_bug_reports if host_redirect_bugs
        - code 302 location https://en.opensuse.org/Code_of_Conduct          if host_redirect_coc
        - code 301 location https://doc.opensuse.org                         if host_redirect_doc
        - code 301 location https://en.opensuse.org/Portal:Education         if host_redirect_education
        - code 301 prefix   https://events.opensuse.org                      if host_redirect_events
        - code 301 location https://en.opensuse.org/Git                      if host_redirect_git
        - code 301 location https://en.opensuse.org/Portal:Support           if host_redirect_help
        - code 302 location https://opensuse.github.io/fuel-ignition/        if host_redirect_ignite
        - code 301 location https://github.com/openSUSE/obs-service-format_spec_file/blob/master/README.md if host_redirect_license
        - code 302 location https://manpages.opensuse.org                    if host_redirect_man
        - code 301 location https://studioexpress.opensuse.org               if host_redirect_susestudio
        - code 301 location https://www.youtube.com/user/opensusetv          if host_redirect_tube
        - code 301 location https://en.opensuse.org/Upgrade                  if host_redirect_upgrade
        - code 301 prefix   https://en.opensuse.org                          if host_redirect_wiki
        - code 301 prefix   https://de.opensuse.org                          if host_redirect_wiki_de
        - code 301 prefix   https://languages.opensuse.org                   if host_redirect_wiki_gone
        - code 301 location https://www.uyuni-project.org/pages/contact.html if host_lists_uyuni_project

        - code 308 location https://id.suse.com/if/flow/registration/        if host_legacy_auth path_legacy_auth_register

    # services routed from login proxies
    http-login:
      acls:                                # daffy1              # daffy2
        - src_login_pre       src          2a07:de40:b280:86::11 2a07:de40:b280:86::12
        - src_login           var(req.is_src_login) -m bool
        - annoying_networks   req.hdr_ip(X-Forwarded-For)  -f /etc/haproxy/blacklists/networks -n
        - annoying_useragents hdr_sub(User-Agent)          -i -f /etc/haproxy/blacklists/useragents
        - method_get          method                       GET
        - odd_clients         req.hdr_cnt(Accept-Language) 0

        {{ berghain_acls() }}

        - path_api          path         /api
        - path_apiphp       path         /api.php
        - path_favicon      path         /favicon.ico
        - path_indexphp     path_beg     /index.php
        - path_rails        path         /rails
        - path_robots       path         /robots.txt
        - path_security     path_end     /.well-known/security.txt

        - suffix_asp        path_end    .asp
        - suffix_asp        path_end    .aspx
        - suffix_php        path_end    .php
        - suffix_xml        path_end    .xml

        - host_events       hdr(host)    events.opensuse.org
        - host_events       hdr(host)    events-test.opensuse.org
        - host_elections    hdr(host)    elections.opensuse.org
        - host_hackweek     hdr(host)    hackweek.opensuse.org
        - host_tsp          hdr(host)    tsp.opensuse.org
        - host_tsp          hdr(host)    tsp-test.opensuse.org
        {%- for wiki in [
              'cn', 'cs', 'de', 'el', 'en', 'es', 'files', 'fr', 'hu', 'it', 'ja', 'languages',
              'nl', 'old-en', 'old-de', 'pl', 'pt', 'ru', 'sv', 'tr', 'zh', 'zh-tw',
            ]
        %}
        - host_mediawiki    hdr(host)    {{ wiki }}.opensuse.org
        {%- endfor %}

        - cookie_os_session      req.cook(openSUSE_Session2)  -m found

        - param_mw_feed          urlp(feed)                   atom
        - param_mw_hide          urlp(hideanons)              -m found
        - param_mw_hide          urlp(hidebots)               -m found
        - param_mw_hide          urlp(hidecategorization)     -m found
        - param_mw_hide          urlp(hideminor)              -m found
        - param_mw_hide          urlp(hidemyself)             -m found
        - param_mw_limit         urlp(limit)                  -m found

        - param_mw_high_limit    urlp(limit)                  -m int eq 0
        - param_mw_high_limit    urlp(limit)                  -m int gt 99
        - param_mw_high_limit    urlp(limit)                  -m len 0

        - param_mw_days_from     urlp(days)                   -m int gt 0
        - param_mw_days_from     urlp(from)                   -m int gt 0

      use_backends:
        {{ berghain_use_backend({
              'events': '!path_api !suffix_xml',
              'hackweek':  '!path_rails',
              'mediawiki': '!param_mw_feed !path_apiphp',
              'tsp': '',
        }) }}

        - security_txt      if path_security

        - dale              if src_login host_events
        - elections         if src_login host_elections
        - hackweek          if src_login host_hackweek
        - tsp               if src_login host_tsp
        - riesling          if src_login host_mediawiki

    http-misc:
      acls:
        - annoying_networks   src                  -f /etc/haproxy/blacklists/networks -n
        - annoying_useragents hdr_sub(User-Agent)  -i -f /etc/haproxy/blacklists/useragents
        - is_ssl              dst_port    443
        - method_get          method      GET

        {{ berghain_acls() }}

        - path_favicon        path        /favicon.ico
        - path_robots         path        /robots.txt
        - path_security       path_end    /.well-known/security.txt

        - path_git_refs                   path_reg        ^/[a-zA-Z0-9-_+]+/[a-zA-Z0-9-_+]+(\.git)?/info/refs$
        - param_git_service_pack          urlp(service)   git-receive-pack || git-upload-pack

        {%- for host_pagure in ['code', 'pages', 'ev', 'releases'] %}
        - host_pagure     hdr(host)   -i {{ host_pagure }}.opensuse.org
        {%- endfor %}
      use_backends:
        {{ berghain_use_backend({
              'pagure': '!{ var(req.is_git_refs_service_pack) -m bool }',
        }) }}

        - security_txt                if path_security
        - code_robots_txt             if host_pagure path_robots
        - pagure                      if host_pagure
      redirects:
        - scheme https    code 301    if !is_ssl

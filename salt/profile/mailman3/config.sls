mailman_conf_file:
  file.managed:
    - name: /etc/mailman.cfg
    - source: salt://profile/mailman3/files/mailman.cfg
    - template: jinja
    - watch_in:
      - service: mailman_service

mailman_web_settings_file:
  file.managed:
    - name: /etc/mailman3/settings.py
    - source: salt://profile/mailman3/files/settings.py
    - template: jinja
    - watch_in:
      - service: mailman_web_service

mailman_web_custom_code:
  file.managed:
    - names:
        - /srv/www/webapps/mailman/web/oidc_adapter.py:
            - source: salt://profile/mailman3/files/oidc_adapter.py
        - /srv/www/webapps/mailman/web/urls_local.py:
            - source: salt://profile/mailman3/files/urls_local.py
    - mode: '0644'
    - user: root
    - group: root
    - watch_in:
      - service: mailman_web_service

mailman_hyperkitty_conf:
  file.managed:
    - name: /etc/hyperkitty.cfg
    - source: salt://profile/mailman3/files/hyperkitty.cfg
    - template: jinja
    - watch_in:
      - service: mailman_web_service

/srv/www/webapps/mailman/web/secret.txt:
  file.managed:
    - contents_pillar: profile:mailman3:secret_txt
    - mode: '0640'
    - user: mailmanweb
    - group: mailmanweb

mailman_nginx_conf:
  file.managed:
    - name: /etc/nginx/conf.d/lists.opensuse.org.conf
    - source: salt://profile/mailman3/files/nginx.conf
    - watch_in:
      - service: mailman_web_service

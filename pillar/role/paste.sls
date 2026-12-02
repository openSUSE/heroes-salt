{%- from 'macros.jinja' import redis %}

include:
{% if salt['grains.get']('include_secrets', True) %}
  - secrets.role.paste
{% endif %}
  - role.common.nginx

profile:
  paste:
    database_name: paste
    database_user: paste
    database_host: postgresql.infra.opensuse.org
    # OIDC secret and s3 secrets are in pillar/secrets/role/paste.sls
    openidc:
      client_id: paste.opensuse.org

nginx:
  servers:
    managed:
      paste.opensuse.org.conf:
        config:
          {%- for suffix in ['', '-test'] %}
          - server:
              - listen: '[::]:80'
              - server_name: paste{{ suffix }}.opensuse.org
              - root: /srv/www/paste-o-o/public
              - client_max_body_size: 20m
              - keepalive_timeout: 5
              - try_files $uri/index.html $uri @paste
              - location @paste:
                  - proxy_set_header: X-Forwarded-For $proxy_add_x_forwarded_for
                  - proxy_set_header: Host $http_host
                  - proxy_pass: 'http://unix:/run/paste{{ suffix }}/puma'
              - error_page: 500 502 503 504 /50x.html
              - location = /50x.html:
                  - root: /srv/www/htdocs
              - access_log: /var/log/nginx/paste.access.log combined
              - error_log: /var/log/nginx/paste.error.log
          {%- endfor %}
        enabled: True

groups:
  redis:
    system: true
    members:
      - paste

{{ redis(['paste', 'paste-test'], False, 2) }}

zypper:
  repositories:
    devel:languages:ruby:
      baseurl: https://$mirror_ext/repositories/devel:/languages:/ruby/$releasever/
      priority: 100
      refresh: True
    # https://src.opensuse.org/openSUSE/Leap/issues/162
    graphics:
      baseurl: https://$mirror_ext/repositories/graphics/$releasever/
      gpgkey: https://$mirror_ext/repositories/graphics/$releasever/repodata/repomd.xml.key
      priority: 100
      refresh: True

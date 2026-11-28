FROM phusion/baseimage:noble-1.0.3
ARG nginx_port=8888
ENV NGINX_PORT=$nginx_port
ENV NGINX_HOST=0.0.0.0
ENV STATIC_URL=max_static
ENV EMAIL_CREDENTIALS_FILE=common_static/files/credentials.json
ENV EMAIL_TOKEN_FILE=common_static/files/token_email.pickle
ENV EMAIL_RECIPIENT_LIST=NOONE@gmail.com,

# Cache-bust for the apt layer below. Pass a changing value
# (e.g. --build-arg APT_REFRESH=$(date +%Y%m%d)) to force a fresh
# apt-get update + upgrade so security patches are always pulled in
# on rebuild, without needing `docker build --no-cache`.
ARG APT_REFRESH=unset

RUN echo "apt refresh: $APT_REFRESH" && \
    apt-get update && \
    apt-get upgrade -y --no-install-recommends && \
    apt-get install -y --no-install-recommends \
        python3-pip \
        build-essential \
        python3-venv \
        python3-dev \
        git \
        nginx && \
    rm -rf /var/lib/apt/lists/*

CMD ["/sbin/my_init"]

COPY . /django_steps
RUN chmod +x /django_steps/entrypoint.sh && \
    mkdir -p /var/log/uwsgi && \
    python3 -m venv /venv && \
    /venv/bin/pip install -r /django_steps/requirements.txt

# create nginx conf files
RUN /venv/bin/python /django_steps/docker_templates/render.py < /django_steps/docker_templates/nginx.j2 > /etc/nginx/sites-available/maxmakagonov
RUN ln -s /etc/nginx/sites-available/maxmakagonov /etc/nginx/sites-enabled/maxmakagonov

# create uswgi.ini and start uwsgi server
RUN /venv/bin/python /django_steps/docker_templates/render.py < /django_steps/docker_templates/uwsgi.j2 > /django_steps/uwsgi_steps.ini

EXPOSE $NGINX_PORT

ENTRYPOINT ["/django_steps/entrypoint.sh"]

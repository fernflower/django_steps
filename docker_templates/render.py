#!/usr/bin/env python3
"""Render a jinja2 template from stdin to stdout using environment variables.

Drop-in replacement for `j2 template.j2` (j2cli is abandoned and breaks on
Python 3.12 because it imports the removed `imp` module). Uses jinja2, which
is already a project dependency.
"""
import os
import sys

from jinja2 import Template

sys.stdout.write(Template(sys.stdin.read()).render(**os.environ))

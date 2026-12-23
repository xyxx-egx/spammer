# Makefile — spammer.pyc (TUI bootstrap, universal, Termux-aware)
.RECIPEPREFIX = >

PY         ?= python3
PY_VERSION ?= 3.14
ARGS       ?=
OTP_PHONE  ?=
SERVER_URL ?= https://www.olx.co.id

.PHONY: install run

install:
>@if [ -n "$$TERMUX_VERSION" ] || [ -d "/data/data/com.termux" ]; then \
>echo "[INFO] Termux detected - skipping pip self-upgrade"; \
>echo "[INFO] Update pip via: pkg upgrade python-pip"; \
>else \
>$(PY) -m pip install --upgrade pip --quiet; \
>fi
>@$(PY) -m pip install --quiet requests curl_cffi
>@echo "[ OK ] Install selesai (requests, curl_cffi)"

run:
>@PY="$(PY)" PY_VERSION="$(PY_VERSION)" SERVER_URL="$(SERVER_URL)" bash bootstrap.sh
>@if [ -n "$(OTP_PHONE)" ]; then \
>OTP_PHONE="$(OTP_PHONE)" $(PY) otp.py $(ARGS); \
>else \
>$(PY) spammer.pyc $(ARGS); \
>fi

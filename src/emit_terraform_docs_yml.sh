#!/bin/sh
#
# src/emit_terraform_docs_yml.sh
#
# Choose the terraform-docs configuration for the lint step. A repository with
# its own configuration keeps it. Any other repository gets the default below,
# written outside the workspace so the checkout stays clean.

set -euf

: "${RUNNER_TEMP:?RUNNER_TEMP is required}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT is required}"

for file in \
  .terraform-docs.yml \
  .terraform-docs.yaml \
  .config/terraform-docs.yml \
  .config/terraform-docs.yaml; do
  if [ -f "${file}" ]; then
    printf '%s\n' "Found an existing terraform-docs configuration: ${file}"
    printf '%s\n' "config=${file}" >>"${GITHUB_OUTPUT}"
    exit 0
  fi
done

config_dir="${RUNNER_TEMP}/lint-terraform-docs"
config="${config_dir}/.terraform-docs.yml"

printf '%s\n' "No terraform-docs configuration found, writing the default to ${config}"
mkdir -p "${config_dir}"

cat >"${config}" <<'EOF'
formatter: markdown table

recursive:
  enabled: false

content: |-
  {{ .Requirements }}

  {{ .Providers }}

  {{ .Modules }}

  {{ .Inputs }}

  {{ .Resources }}

  {{ .Outputs }}

output:
  file: README.md
  mode: inject

settings:
  lockfile: false
EOF

printf '%s\n' "config=${config}" >>"${GITHUB_OUTPUT}"

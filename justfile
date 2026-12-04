set shell := ["bash", "-euo", "pipefail", "-c"]

export BUILDX_BAKE_ENTITLEMENTS_FS := "0"

[private]
default:
    @just --justfile "{{ justfile() }}" --list

# List entries of a content kind.
list kind="playgrounds":
    #!/usr/bin/env bash
    set -euo pipefail

    case "{{ kind }}" in
      playground|playgrounds) dir="playgrounds" ;;
      vendor|vendors) dir="vendors" ;;
      *) echo "Unsupported kind: {{ kind }}" >&2; exit 1 ;;
    esac

    for d in "{{ justfile_directory() }}/$dir"/*; do
      [[ -f "$d/manifest.nix" ]] && basename "$d"
    done

# Build content for a kind/name/channel, print the resulting store path.
build kind name channel="dev":
    #!/usr/bin/env bash
    set -euo pipefail

    singular="{{ kind }}"
    singular="${singular%s}"
    nix build --no-write-lock-file --print-out-paths --no-link ".#${singular}-{{ name }}-{{ channel }}"

# Build the bake-file derivation for an image module and print its store path.
bake-file name channel="dev":
    @nix build --no-write-lock-file --print-out-paths --no-link ".#bake-{{ name }}-{{ channel }}"

# Print the content directory path.
content-dir kind name channel="dev":
    #!/usr/bin/env bash
    set -euo pipefail

    out=$(just --justfile "{{ justfile() }}" build {{ kind }} {{ name }} {{ channel }})
    printf '%s/content\n' "$out"

# Docker buildx bake invocation.
bake name channel="dev" *target:
    #!/usr/bin/env bash
    set -euo pipefail

    bake=$(just --justfile "{{ justfile() }}" bake-file {{ name }} {{ channel }})
    if [[ ! -f "$bake" ]]; then
      echo "No bake file for '{{ name }}' on channel '{{ channel }}'" >&2
      exit 1
    fi
    docker buildx bake -f "$bake" {{ target }}

# Push a built content output via labctl.
[private]
push-output kind out:
    #!/usr/bin/env bash
    set -euo pipefail

    out="{{ out }}"

    if [[ -d "$out/content" ]]; then
      dir="$out/content"
    elif [[ -d "$out/dist" ]]; then
      dir="$out/dist"
    else
      echo "No content/ or dist/ in $out" >&2
      exit 1
    fi

    if [[ -f "$out/.content-name" ]]; then
      content_name=$(<"$out/.content-name")
    elif [[ -f "$dir/manifest.yaml" ]]; then
      content_name=$(yq -r .name "$dir/manifest.yaml")
    else
      echo "Could not determine content name from $out" >&2
      exit 1
    fi

    if [[ -z "$content_name" || "$content_name" == "null" ]]; then
      echo "Content name is empty" >&2
      exit 1
    fi

    echo "Deploying $content_name from $dir"
    case "{{ kind }}" in
      playground|playgrounds)
        labctl playground update "$content_name" --dir "$dir" --force
        ;;
      *)
        singular="{{ kind }}"
        singular="${singular%s}"
        labctl content push --dir "$dir" --force "$singular" "$content_name"
        ;;
    esac

# Deploy content via labctl.
deploy kind name channel="dev":
    #!/usr/bin/env bash
    set -euo pipefail

    out=$(just --justfile "{{ justfile() }}" build {{ kind }} {{ name }} {{ channel }})
    just --justfile "{{ justfile() }}" push-output {{ kind }} "$out"

# Build and push an image module via docker buildx bake.
bake-push name channel="dev" *target:
    #!/usr/bin/env bash
    set -euo pipefail

    bake=$(just --justfile "{{ justfile() }}" bake-file {{ name }} {{ channel }})
    if [[ ! -f "$bake" ]]; then
      echo "No bake file for '{{ name }}' on channel '{{ channel }}'" >&2
      exit 1
    fi
    docker buildx bake --push -f "$bake" {{ target }}

# Full cycle: build content → push produced images → deploy.
publish kind name channel="dev" *target:
    #!/usr/bin/env bash
    set -euo pipefail

    echo "==> Build content..."
    out=$(just --justfile "{{ justfile() }}" build {{ kind }} {{ name }} {{ channel }})

    if [[ -f "$out/docker-bake.json" ]]; then
      echo "==> Bake + push images..."
      docker buildx bake --push -f "$out/docker-bake.json" {{ target }}
    else
      echo "==> No bake file produced, skipping image push"
    fi

    echo "==> Deploy..."
    just --justfile "{{ justfile() }}" push-output {{ kind }} "$out"

    echo "==> Done"

# Export one frame of an .excalidraw file to SVG (same output as the Excalidraw app).
export-frame file frame out:
    #!/usr/bin/env bash
    set -euo pipefail

    tools="{{ justfile_directory() }}/tools/excalidraw"
    [[ -d "$tools/node_modules" ]] || bun install --cwd "$tools" --frozen-lockfile
    bun run "$tools/export-frame.mjs" "{{ absolute_path(file) }}" "{{ frame }}" "{{ absolute_path(out) }}"

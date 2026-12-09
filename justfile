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

# Print the platform name of a built content output.
[private]
output-name out:
    #!/usr/bin/env bash
    set -euo pipefail

    out="{{ out }}"

    if [[ -f "$out/.content-name" ]]; then
      content_name=$(<"$out/.content-name")
    elif [[ -f "$out/content/manifest.yaml" ]]; then
      content_name=$(yq -r .name "$out/content/manifest.yaml")
    elif [[ -f "$out/dist/manifest.yaml" ]]; then
      content_name=$(yq -r .name "$out/dist/manifest.yaml")
    else
      echo "Could not determine content name from $out" >&2
      exit 1
    fi

    if [[ -z "$content_name" || "$content_name" == "null" ]]; then
      echo "Content name is empty" >&2
      exit 1
    fi

    printf '%s\n' "$content_name"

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

    content_name=$(just --justfile "{{ justfile() }}" output-name "$out")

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
    content_name=$(just --justfile "{{ justfile() }}" output-name "$out")
    content_dir="$out/content"
    [[ -d "$content_dir" ]] || content_dir="$out/dist"
    just --justfile "{{ justfile() }}" ensure {{ kind }} "$content_name" "$content_dir"
    just --justfile "{{ justfile() }}" push-output {{ kind }} "$out"

    echo "==> Done"

# Print the page URL of an entry on a channel (empty if it doesn't exist on the platform yet).
url kind name channel="dev":
    #!/usr/bin/env bash
    set -euo pipefail

    out=$(just --justfile "{{ justfile() }}" build {{ kind }} {{ name }} {{ channel }})
    content_name=$(just --justfile "{{ justfile() }}" output-name "$out")
    just --justfile "{{ justfile() }}" page-url {{ kind }} "$content_name"

# Build content and its images without pushing anything.
check kind name channel="dev":
    #!/usr/bin/env bash
    set -euo pipefail

    echo "==> Build content..."
    out=$(just --justfile "{{ justfile() }}" build {{ kind }} {{ name }} {{ channel }})

    if [[ -f "$out/docker-bake.json" ]]; then
      echo "==> Bake images..."
      docker buildx bake -f "$out/docker-bake.json"
    else
      echo "==> No bake file produced, skipping image build"
    fi

# Print the content changed between two git revisions as a JSON array of {kind, name}.
changed base="" head="HEAD":
    #!/usr/bin/env bash
    set -euo pipefail

    cd "{{ justfile_directory() }}"

    base="{{ base }}"
    head="{{ head }}"

    kinds=(playgrounds tutorials vendors challenges trainings courses)

    # Changes to these files affect every entry.
    # Disabled for now: changing them doesn't redeploy everything.
    # shared='^(flake\.(nix|lock)|vars\.nix|justfile|nix/)'

    # Entries (<kind dir>/<name>) that exist at the head revision.
    entries() {
      for dir in "${kinds[@]}"; do
        git ls-tree --name-only "$head" "$dir/" | while read -r path; do
          if git cat-file -e "$head:$path/manifest.nix" 2>/dev/null; then
            echo "$path"
          fi
        done
      done
    }

    all=$(entries)

    # An empty base means everything (e.g. the first push or a force push).
    if [[ -z "$base" ]]; then
      changed="$all"
    else
      files=$(git diff --name-only "$base...$head")

      changed=$(
        while read -r file; do
          [[ "$file" == */*/* ]] || continue
          rest="${file#*/}"
          entry="${file%%/*}/${rest%%/*}"
          if grep -qxF "$entry" <<<"$all"; then
            echo "$entry"
          fi
        done <<<"$files"
      )

      # if grep -qE "$shared" <<<"$files"; then
      #   changed="$all"
      # fi
    fi

    sort -u <<<"$changed" | jq -Rnc '
      [inputs
        | select(test("^[a-z]+s/[a-z0-9][a-z0-9-]*$"))
        | split("/")
        | {kind: (.[0] | rtrimstr("s")), name: .[1]}]
    '

# Print the preview name of a built dev output: the dev name with its .dev suffix replaced by .<id>.
[private]
preview-name out id:
    #!/usr/bin/env bash
    set -euo pipefail

    id="{{ id }}"
    if [[ ! "$id" =~ ^[a-z0-9][a-z0-9-]*$ ]]; then
      echo "Invalid preview id: $id" >&2
      exit 1
    fi

    dev_name=$(just --justfile "{{ justfile() }}" output-name "{{ out }}")
    if [[ "$dev_name" != *.dev ]]; then
      echo "Dev name '$dev_name' does not end in .dev" >&2
      exit 1
    fi

    printf '%s.%s\n' "${dev_name%.dev}" "$id"

# Print the page URL of a piece of content on the platform (empty if it doesn't exist).
[private]
page-url kind name:
    #!/usr/bin/env bash
    set -euo pipefail

    kind="{{ kind }}"
    kind="${kind%s}"

    case "$kind" in
      playground)
        if labctl playground manifest "{{ name }}" >/dev/null 2>&1; then
          echo "https://labs.iximiuz.com/playgrounds/{{ name }}"
        fi
        ;;
      *)
        labctl content list --kind "$kind" \
          | NAME="{{ name }}" yq -r ".${kind}s[] | select(.name == strenv(NAME)) | .pageUrl"
        ;;
    esac

# Create a piece of content on the platform unless it already exists.
[private]
ensure kind name dir:
    #!/usr/bin/env bash
    set -euo pipefail

    kind="{{ kind }}"
    kind="${kind%s}"

    if [[ -n "$(just --justfile "{{ justfile() }}" page-url "$kind" "{{ name }}")" ]]; then
      exit 0
    fi

    echo "Creating $kind {{ name }}"
    case "$kind" in
      playground)
        manifest="{{ dir }}/manifest.yaml"
        labctl playground create --quiet --base "$(yq -r .base "$manifest")" --file "$manifest" "{{ name }}"
        ;;
      *)
        # create pulls sample files unless the target directory exists: hand it an empty one.
        scratch=$(mktemp -d)
        trap 'rm -rf "$scratch"' EXIT
        labctl content create --no-open --quiet --dir "$scratch" "$kind" "{{ name }}"
        ;;
    esac

# Publish the dev channel of an entry as a preview named <dev-name>.<id> (e.g. id=pr-12), optionally writing a JSON summary to `result`.
preview kind name id result="":
    #!/usr/bin/env bash
    set -euo pipefail

    kind="{{ kind }}"
    kind="${kind%s}"
    id="{{ id }}"

    echo "==> Build content..."
    out=$(just --justfile "{{ justfile() }}" build "$kind" {{ name }} dev)
    preview_name=$(just --justfile "{{ justfile() }}" preview-name "$out" "$id")

    # Store paths are read-only: stage a writable copy to rename.
    stage=$(mktemp -d)
    trap 'chmod -R u+w "$stage"; rm -rf "$stage"' EXIT
    cp -RL "$out/." "$stage/"
    chmod -R u+w "$stage"

    export PREVIEW_NAME="$preview_name"
    export PREVIEW_PREFIX="$(tr '[:lower:]' '[:upper:]' <<<"$id"): "

    case "$kind" in
      playground)
        # Anyone with the link can open and start a preview, but it stays out of the catalog.
        yq -i '
          .name = strenv(PREVIEW_NAME)
          | .title |= sub("^DEV: "; strenv(PREVIEW_PREFIX))
          | .playground.accessControl = {"canList": ["owner"], "canRead": ["anyone"], "canStart": ["anyone"]}
        ' "$stage/content/manifest.yaml"
        ;;
      *)
        printf '%s' "$preview_name" > "$stage/.content-name"
        # Double-quote every string: yq re-emits a multi-line quoted string (e.g. a
        # course description) with its closing quote at column 0, which the platform's
        # YAML parser rejects as invalid front matter.
        yq -i --front-matter=process '
          .title |= sub("^DEV: "; strenv(PREVIEW_PREFIX))
          | (.. | select(tag == "!!str")) style="double"
        ' "$stage/content/index.md"
        ;;
    esac

    if [[ -f "$out/docker-bake.json" ]]; then
      echo "==> Bake + push images..."
      docker buildx bake --push -f "$out/docker-bake.json"
    else
      echo "==> No bake file produced, skipping image push"
    fi

    echo "==> Deploy..."
    just --justfile "{{ justfile() }}" ensure "$kind" "$preview_name" "$stage/content"
    just --justfile "{{ justfile() }}" push-output "$kind" "$stage"

    # Playgrounds carry access control in their manifest (see above). Other content
    # has none in its files: set it through the API, the way the web UI does.
    # Anyone with the link can open the preview, but it stays out of listings.
    if [[ "$kind" != playground ]]; then
      echo "==> Open up access..."
      case "$kind" in
        vendor) access='{"canList": ["owner"], "canPreview": ["anyone"], "canRead": ["anyone"]}' ;;
        *) access='{"canList": ["owner"], "canPreview": ["anyone"], "canRead": ["anyone"], "canStart": ["anyone"]}' ;;
      esac
      jq -nc --argjson access "$access" '{accessControl: $access}' \
        | labctl api "/${kind}s/$preview_name" --method PATCH --input - --silent
    fi

    url=$(just --justfile "{{ justfile() }}" page-url "$kind" "$preview_name")
    echo "==> Preview: ${url:-$preview_name}"

    if [[ -n "{{ result }}" ]]; then
      jq -n \
        --arg kind "$kind" --arg name "{{ name }}" --arg preview "$preview_name" --arg url "$url" \
        '{kind: $kind, name: $name, preview: $preview, url: $url}' > "{{ result }}"
    fi

# Remove the preview of an entry published with `preview`.
unpreview kind name id:
    #!/usr/bin/env bash
    set -euo pipefail

    kind="{{ kind }}"
    kind="${kind%s}"

    out=$(just --justfile "{{ justfile() }}" build "$kind" {{ name }} dev)
    preview_name=$(just --justfile "{{ justfile() }}" preview-name "$out" "{{ id }}")

    if [[ -z "$(just --justfile "{{ justfile() }}" page-url "$kind" "$preview_name")" ]]; then
      echo "No preview $kind $preview_name to remove"
      exit 0
    fi

    echo "Removing $kind $preview_name"
    case "$kind" in
      playground) labctl playground remove --force "$preview_name" ;;
      *) labctl content remove --force "$kind" "$preview_name" ;;
    esac

# Export one frame of an .excalidraw file to SVG (same output as the Excalidraw app).
export-frame file frame out:
    #!/usr/bin/env bash
    set -euo pipefail

    tools="{{ justfile_directory() }}/tools/excalidraw"
    [[ -d "$tools/node_modules" ]] || bun install --cwd "$tools" --frozen-lockfile
    bun run "$tools/export-frame.mjs" "{{ absolute_path(file) }}" "{{ frame }}" "{{ absolute_path(out) }}"

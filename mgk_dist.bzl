load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_mgk_dist(name, project, files, gki_modules_load = None, uapi_headers = None, **kwargs):
    # `files` are output basenames of the kernel build. Collect each one from the
    # kernel targets (GKI build first, so GKI modules win) into one flat set.
    srcs = [
        ":{}_kernel_aarch64.user".format(project),
        ":{}.user".format(project),
        ":{}_customer_modules_install.user".format(project),
    ]
    if gki_modules_load:
        srcs.append(gki_modules_load)
    native.genrule(
        name = name + "_flat",
        srcs = srcs,
        outs = ["flat/" + f for f in files],
        cmd = """
set -e
idx=$$(mktemp)
for s in $(SRCS); do
  if [ -d "$$s" ]; then find -L "$$s" -type f; else echo "$$s"; fi
done > "$$idx"
for o in $(OUTS); do
  n=$$(basename "$$o")
  p=$$(awk -v n="$$n" -F/ '$$NF==n {print; exit}' "$$idx")
  if [ -z "$$p" ]; then echo "mgk_dist: WARNING missing $$n" >&2; : > "$$o"; continue; fi
  cp -L "$$p" "$$o"
done
""",
    )
    data = [":" + name + "_flat"]
    if uapi_headers:
        data.append(uapi_headers)
    copy_to_dist_dir(
        name = name + "_dist",
        data = data,
        flat = True,
    )
    if uapi_headers:
        copy_to_dist_dir(
            name = name + "_uapi_headers_dist",
            data = [uapi_headers],
            flat = True,
        )

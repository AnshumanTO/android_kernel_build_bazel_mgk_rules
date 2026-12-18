load("//build/bazel_common_rules/dist:dist.bzl", "copy_to_dist_dir")

def define_mgk_dist(name, project, files, gki_modules_load = None, uapi_headers = None, **kwargs):
    # `files` are output basenames of the kernel build, not labels; the
    # kernel targets below already produce all of them.
    data = [
        ":{}.user".format(project),
        ":{}_kernel_aarch64.user".format(project),
        ":{}_customer_modules_install.user".format(project),
    ]
    for f in [gki_modules_load, uapi_headers]:
        if f:
            data.append(f)
    copy_to_dist_dir(
        name = name + "_dist",
        data = data,
        flat = False,
    )

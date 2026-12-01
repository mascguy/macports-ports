# -*- coding: utf-8; mode: tcl; c-basic-offset: 4; indent-tabs-mode: nil; tab-width: 4; truncate-lines: t -*- vim:fenc=utf-8:ft=tcl:et:sw=4:ts=4:sts=4

#===================================================================================================
#
# Portgroup to simplify declaration of stub ports/subports
#
#---------------------------------------------------------------------------------------------------
#
# Usage:
#   PortGroup           stub 1.0
#
#   name                my_name
#   version             my_version
#   revision            my_revision
#   categories          my_category
#   description         my_description
#   long_description    my_long_description
#
# Optional Declarations:
#   * license           - default: Permissive
#   * maintainers       - default: nomaintainer
#   * homepage          - default: empty
#
# PG Options:
#   * stub.subport_name - override subport name, for README location
#   * stub.readme       - whether to create README; defaults to yes
#   * stub.clear_all    - clear everything possible; defaults to no
#
#===================================================================================================

namespace eval stub {}

options stub.subport_name
default stub.subport_name ${subport}

options stub.readme
default stub.readme yes

# Clear everything possible
options stub.clear_all
default stub.clear_all no

proc stub::post_destroot {} {
    set create_readme [option stub.readme]
    if { ${create_readme} } {
        global destroot prefix

        set subport_name [option stub.subport_name]
        set docdir ${destroot}${prefix}/share/doc/${subport_name}
        xinstall -d ${docdir}
        system "echo ${subport_name} is a stub port > ${docdir}/README"
    }
}

proc stub::setup_stub {} {
    global PortInfo
    set clear_all [option stub.clear_all]

    if { ![info exists PortInfo(maintainers)] } {
        maintainers     nomaintainer
    }

    if { ![info exists PortInfo(homepage)] } {
        homepage
    }

    if { ![info exists PortInfo(license)] || ${PortInfo(license)} eq "unknown" } {
        license         Permissive
    }

    fetch.type          standard
    patchfiles
    distfiles
    use_configure       no

    if { ${clear_all} } {
        conflicts
        universal_variant   no
        supported_archs     noarch
        installs_libs       no
        license_noconflict

        use_automake        no
        use_autoconf        no
        use_autoreconf      no
        configure.args
        build.type
        macosx_deployment_target

        depends_fetch
        depends_extract
        depends_build
        depends_lib
        depends_run
        depends_test

        startupitem.create  no
        startupitems

        default_variants
        livecheck.type      none
    }

    build {}
    destroot {}

    post-destroot {
        stub::post_destroot
    }
}

# callback after port is parsed
port::register_callback stub::setup_stub

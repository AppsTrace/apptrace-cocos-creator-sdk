enable_language(OBJC)

function(apptrace_add_to_target target)
    set(module_dir "${CMAKE_CURRENT_FUNCTION_LIST_DIR}")
    set(sdk_dir "${module_dir}/ApptraceSDK")
    set(sdk_library "${sdk_dir}/libApptraceSDK.a")
    if(CMAKE_OSX_SYSROOT MATCHES "[Ii][Pp]hone[Ss]imulator")
        set(sdk_library "${sdk_dir}/simulator/libApptraceSDK.a")
    endif()

    set(bridge_source "${module_dir}/ApptraceBridge.m")
    set_property(SOURCE "${bridge_source}" APPEND PROPERTY COMPILE_OPTIONS "-fobjc-arc")
    target_sources("${target}" PRIVATE "${bridge_source}")
    target_link_libraries("${target}" "${sdk_library}")

    set(privacy_files
        "${module_dir}/ApptracePrivacy.bundle/Info.plist"
        "${module_dir}/ApptracePrivacy.bundle/PrivacyInfo.xcprivacy"
    )
    set_source_files_properties(${privacy_files} PROPERTIES
        MACOSX_PACKAGE_LOCATION "Resources/ApptracePrivacy.bundle"
    )
    target_sources("${target}" PRIVATE ${privacy_files})
endfunction()

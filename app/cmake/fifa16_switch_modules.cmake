# fifa16-nx (adapted from brazuca-nx wc14_switch_modules.cmake): link the game's three DLL modules
# (CardsDLLzf.xex.dll, powdllzf.xex.dll, FootballCompEngzf.xex.dll) statically inside the Switch NRO.
if(NOT REXGLUE_PLATFORM_SWITCH)
    return()
endif()

get_property(_fifa16_modules GLOBAL PROPERTY REXGLUE_DLL_MODULE_TARGETS)
set(_fifa16_module_objects)
foreach(_fifa16_module IN LISTS _fifa16_modules)
    if(NOT TARGET ${_fifa16_module})
        continue()
    endif()
    string(REGEX REPLACE "^renut_" "" _fifa16_short "${_fifa16_module}")
    string(REGEX REPLACE "_xex$" "" _fifa16_short "${_fifa16_short}")
    set(_fifa16_dir "${CMAKE_CURRENT_BINARY_DIR}/fifa16_modules")
    set(_fifa16_merged "${_fifa16_dir}/${_fifa16_module}.merged.o")
    set(_fifa16_object "${_fifa16_dir}/${_fifa16_module}.o")
    add_custom_command(
        OUTPUT "${_fifa16_object}"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${_fifa16_dir}"
        COMMAND "${CMAKE_LINKER}" -r -o "${_fifa16_merged}" "$<FILTER:$<TARGET_OBJECTS:${_fifa16_module}>,EXCLUDE,\\.gch$>"
        COMMAND ${CMAKE_COMMAND} "-DREADELF=${CMAKE_READELF}" "-DOBJCOPY=${CMAKE_OBJCOPY}"
                "-DINPUT=${_fifa16_merged}" "-DOUTPUT=${_fifa16_object}" "-DSHORT=${_fifa16_short}"
                -P "${CMAKE_CURRENT_LIST_DIR}/fifa16_localize.cmake"
        DEPENDS ${_fifa16_module} "${CMAKE_CURRENT_LIST_DIR}/fifa16_localize.cmake"
        COMMAND_EXPAND_LISTS
        VERBATIM
        COMMENT "fifa16: ${_fifa16_module} as one object with local names, for the NRO")
    add_custom_target(${_fifa16_module}_nro_object DEPENDS "${_fifa16_object}")
    add_dependencies(${REXGLUE_HOST_TARGET} ${_fifa16_module}_nro_object)
    list(APPEND _fifa16_module_objects "${_fifa16_object}")
    message(STATUS "fifa16: ${_fifa16_module} goes into the NRO as fifa16_module_${_fifa16_short}_*")
endforeach()

if(_fifa16_module_objects)
    set_source_files_properties(${_fifa16_module_objects} PROPERTIES EXTERNAL_OBJECT TRUE GENERATED TRUE)
    target_sources(${REXGLUE_HOST_TARGET} PRIVATE ${_fifa16_module_objects}
        "${CMAKE_CURRENT_SOURCE_DIR}/src/fifa16_static_modules.cpp")
    target_compile_definitions(${REXGLUE_HOST_TARGET} PRIVATE FIFA16_STATIC_MODULES=1)
endif()

# fifa16-nx (adapted from brazuca-nx wc14_localize.cmake): localize hidden non-COMDAT symbols in a DLL module's
# merged relocatable object and rename its two entry points so all three FIFA 16 DLLs link into the NRO without clashing.
foreach(_var READELF OBJCOPY INPUT OUTPUT SHORT)
    if(NOT DEFINED ${_var})
        message(FATAL_ERROR "fifa16_localize.cmake: ${_var} not set")
    endif()
endforeach()

execute_process(COMMAND "${READELF}" -sW "${INPUT}" OUTPUT_VARIABLE _symtab RESULT_VARIABLE _rc)
if(NOT _rc EQUAL 0)
    message(FATAL_ERROR "readelf failed on ${INPUT}")
endif()

execute_process(COMMAND "${READELF}" -SW "${INPUT}" OUTPUT_VARIABLE _sections RESULT_VARIABLE _rc)
if(NOT _rc EQUAL 0)
    message(FATAL_ERROR "readelf -S failed on ${INPUT}")
endif()
string(REGEX MATCHALL "[^\n]+" _lines "${_sections}")
set(_group_sections)
foreach(_line IN LISTS _lines)
    if(_line MATCHES "^ *\\[ *([0-9]+)\\] +[^ ]+ +[A-Z_]+ +[0-9a-f]+ +[0-9a-f]+ +[0-9a-f]+ +[0-9a-f]+ +([A-Za-z]*G[A-Za-z]*) ")
        list(APPEND _group_sections "${CMAKE_MATCH_1}")
    endif()
endforeach()

string(REGEX MATCHALL "[^\n]+" _lines "${_symtab}")
set(_local)
foreach(_line IN LISTS _lines)
    if(_line MATCHES "^ *[0-9]+: +[0-9a-fA-F]+ +(0x[0-9a-fA-F]+|[0-9]+) +[A-Z_]+ +(GLOBAL|WEAK) +HIDDEN +([0-9]+) +([^ ]+)$")
        set(_name "${CMAKE_MATCH_4}")
        set(_ndx "${CMAKE_MATCH_3}")
        list(FIND _group_sections "${_ndx}" _in_group)
        if(_in_group EQUAL -1)
            list(APPEND _local "${_name}")
        endif()
    endif()
endforeach()
list(REMOVE_DUPLICATES _local)
list(LENGTH _local _count)
list(JOIN _local "\n" _text)
file(WRITE "${OUTPUT}.localize.txt" "${_text}\n")

execute_process(
    COMMAND "${OBJCOPY}" "--localize-symbols=${OUTPUT}.localize.txt"
            --redefine-sym "ReXModule_Register=fifa16_module_${SHORT}_Register"
            --redefine-sym "ReXModule_GetImageInfo=fifa16_module_${SHORT}_GetImageInfo"
            "${INPUT}" "${OUTPUT}"
    RESULT_VARIABLE _rc)
if(NOT _rc EQUAL 0)
    message(FATAL_ERROR "objcopy failed on ${INPUT}")
endif()
list(LENGTH _group_sections _groups)
message(STATUS "fifa16: ${SHORT}: ${_count} hidden symbols made local (${_groups} group sections kept)")

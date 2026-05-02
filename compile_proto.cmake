function (compile_proto)
	find_program(UV_EXECUTABLE NAMES uv REQUIRED DOC "https://docs.astral.sh/uv/")

	set(VENV ${CMAKE_CURRENT_BINARY_DIR}/venv)
	set(VENV_FILE ${VENV}/environment.txt)
	if(CMAKE_HOST_WIN32)
		set(VENV_BIN_DIR ${VENV}/Scripts)
		set(VENV_PYTHON "${VENV_BIN_DIR}/python.exe")
	else()
		set(VENV_BIN_DIR ${VENV}/bin)
		set(VENV_PYTHON "${VENV_BIN_DIR}/python")
	endif()

	set(_freeze_script ${CMAKE_SOURCE_DIR}/cmake/FreezeUvPipFreeze.cmake)

	add_custom_command(
		DEPENDS ${CMAKE_SOURCE_DIR}/lib/nanopb/extra/requirements.txt
		COMMAND ${UV_EXECUTABLE} venv ${VENV}
		COMMAND ${UV_EXECUTABLE} pip install -r ${CMAKE_SOURCE_DIR}/lib/nanopb/extra/requirements.txt --python ${VENV_PYTHON}
		COMMAND ${CMAKE_COMMAND}
			"-DUV_EXECUTABLE=${UV_EXECUTABLE}"
			"-DPYTHON_EXE=${VENV_PYTHON}"
			"-DOUT_FILE=${VENV_FILE}"
			-P ${_freeze_script}
		OUTPUT ${VENV_FILE}
		COMMENT "Setting up Python Virtual Environment (uv)"
	)

	set(NANOPB_GENERATOR ${CMAKE_SOURCE_DIR}/lib/nanopb/generator/nanopb_generator.py)
	set(PROTO_OUTPUT_DIR ${CMAKE_CURRENT_BINARY_DIR}/proto)
	set(PROTO_OUTPUT_DIR ${PROTO_OUTPUT_DIR} PARENT_SCOPE)

	add_custom_command(
		DEPENDS ${VENV_FILE} ${NANOPB_GENERATOR} ${CMAKE_SOURCE_DIR}/proto/enums.proto ${CMAKE_SOURCE_DIR}/proto/config.proto ${CMAKE_SOURCE_DIR}/lib/nanopb/generator/proto/nanopb.proto
		WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
		COMMAND ${CMAKE_COMMAND} -E make_directory ${PROTO_OUTPUT_DIR}
		COMMAND ${VENV_PYTHON} ${NANOPB_GENERATOR}
			-q
			-D ${PROTO_OUTPUT_DIR}
			-I ${CMAKE_SOURCE_DIR}/proto
			-I ${CMAKE_SOURCE_DIR}/lib/nanopb/generator/proto
			${CMAKE_SOURCE_DIR}/proto/enums.proto
		COMMAND ${VENV_PYTHON} ${NANOPB_GENERATOR}
			-q
			-D ${PROTO_OUTPUT_DIR}
			-I ${CMAKE_SOURCE_DIR}/proto
			-I ${CMAKE_SOURCE_DIR}/lib/nanopb/generator/proto
			${CMAKE_SOURCE_DIR}/proto/config.proto
		OUTPUT ${PROTO_OUTPUT_DIR}/config.pb.c ${PROTO_OUTPUT_DIR}/config.pb.h ${PROTO_OUTPUT_DIR}/enums.pb.c ${PROTO_OUTPUT_DIR}/enums.pb.h
		COMMENT "Compiling enums.proto and config.proto"
	)
endfunction()

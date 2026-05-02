# Invoked via: cmake -P cmake/FreezeUvPipFreeze.cmake with -DUV_EXECUTABLE=... -DPYTHON_EXE=... -DOUT_FILE=...
if(NOT UV_EXECUTABLE OR NOT PYTHON_EXE OR NOT OUT_FILE)
  message(FATAL_ERROR "FreezeUvPipFreeze.cmake requires UV_EXECUTABLE, PYTHON_EXE, and OUT_FILE")
endif()
execute_process(
  COMMAND "${UV_EXECUTABLE}" pip freeze --python "${PYTHON_EXE}"
  OUTPUT_FILE "${OUT_FILE}"
  COMMAND_ERROR_IS_FATAL ANY
)

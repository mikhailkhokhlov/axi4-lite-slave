#!/bin/bash

project_name="axi4lite_hw_test"
project_dir="./axi4lite_hw_test"
ic_part="xc7z010clg400-1"
board_part="digilentinc.com:zybo-z7-10:part0:1.2"

ps7_init_script="ps7_init.tcl"
hw_design_wrapper="design_1_wrapper.hdf"
bitstream="design_1_wrapper.bit"

ps7_init_path=""
hw_design_wrapper_path=""
bitstream_path=""

create_project_script="create_project.tcl"
read_write_test_script="read_write_test.tcl"

BUILD=false
TEST=false

check_build() {
    if [[ ! -d "$project_dir" ]]; then
        return 1
    fi

    ps7_init_path=$(find ${project_dir}/${project_name}.srcs -name ${ps7_init_script})
    hw_design_wrapper_path=$(find ${project_dir}/${project_name}.sdk -name ${hw_design_wrapper})
    bitstream_path=$(find ${project_dir}/${project_name}.runs -name ${bitstream})

    local out_files=(
        "${ps7_init_path}"
        "${hw_design_wrapper_path}"
        "${bitstream_path}"
    )

    for file in "${out_files[@]}"; do
        if [[ ! -f "$file" ]]; then
            echo "Missing file: $file"
            return 1
        fi
    done

    return 0
}

do_build() {
    echo
    echo "Create and build Vivado project..."
    echo

    vivado -mode batch -source ${create_project_script} -tclargs ${project_name} ${project_dir} ${ic_part} ${board_part}

    if [[ $? -eq 0 ]]; then
      echo "$create_project_script script executed successfully."
    else
      echo "Error: $create_project_script script execution failed!"
      exit 1
    fi

    if ! check_build; then
        echo "Missing build files."
	exit 1
    fi

    echo
    echo "Build output:"
    echo "-------------------------------------------------------------------------"
    echo ${ps7_init_path}
    echo ${hw_design_wrapper_path}
    echo ${bitstream_path}
    echo "-------------------------------------------------------------------------"

    echo "Build completed."
}

do_run_test() {
    echo
    echo "Run read/write test..."
    echo

    xsct -eval "set argv {$bitstream_path $hw_design_wrapper_path $ps7_init_path}; source $read_write_test_script;"

    if [[ $? -eq 0 ]]; then
        echo
        echo "$read_write_test_script script executed successfully."
    else
        echo
        echo "Error: $read_write_test_script script execution failed!"
        exit 1
    fi

    echo "Tests completed."
}

usage() {
    echo "Usage: $0 [OPTIONS]"
    echo
    echo "Options:"
    echo "  --build       Build project"
    echo "  --run-test    Run tests"
    echo "  --all         Build project and run tests"
    echo "  -h, --help    Show this help"
}

# -------------------------------------------------------------------
# Argument parsing
# -------------------------------------------------------------------

if [[ $# -eq 0 ]]; then
    usage
    exit 1
fi

while [[ $# -gt 0 ]]; do
    case "$1" in
        --build)
            BUILD=true
            ;;
        --run-test)
            TEST=true
            ;;
        --all)
            BUILD=true
            TEST=true
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Error: Unknown option '$1'" >&2
            usage >&2
            exit 1
            ;;
    esac
    shift
done

if [[ "$BUILD" == true ]]; then
    if ! check_build; then
        do_build
    else
        echo "Build skipped: no build required."
    fi
fi

if [[ "$TEST" == true ]]; then
    if ! check_build; then
        echo
        echo "Build does exists. Run build before test."
        echo
        do_build
    fi
    do_run_test
fi

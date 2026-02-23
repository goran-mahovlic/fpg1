#!/bin/bash
echo "Clean ..."
make clean

echo "make pdp1_esp32 ..."
make pdp1_esp32 2>&1 | tee thislog.txt
status=${PIPESTATUS[0]}

if [ $status -ne 0 ]; then
    echo "Build failed with exit code $status"
else
    echo "Build succeeded"
    echo "Show bit file ..."
    ls -al ./build/pdp1_esp32.bit

    echo "Program the ULX3S ..."
    ../fujprog-v48-win64.exe ./build/pdp1_esp32.bit
fi


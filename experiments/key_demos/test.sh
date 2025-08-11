#!/bin/bash

# Test script for BASIC interpreter

echo "=== BASIC Interpreter Test Suite ==="
echo

# Test 1: Simple PRINT
echo "Test 1: Simple PRINT command"
echo 'PRINT "Hello, World!"' | ./basic | grep -q "Hello, World!" && echo "✓ PASS" || echo "✗ FAIL"

# Test 2: Variables and math
echo "Test 2: Variables and arithmetic"
echo -e 'LET A = 10\nLET B = 20\nPRINT A\nPRINT B' | ./basic | grep -q "10" && echo "✓ PASS" || echo "✗ FAIL"

# Test 3: Program mode
echo "Test 3: Program with line numbers"
cat << 'EOF' | ./basic > test3.out 2>&1
10 PRINT "Line 10"
20 PRINT "Line 20"
LIST
RUN
END
EOF
grep -q "Line 10" test3.out && grep -q "Line 20" test3.out && echo "✓ PASS" || echo "✗ FAIL"

# Test 4: GOTO
echo "Test 4: GOTO command"
cat << 'EOF' | timeout 1 ./basic > test4.out 2>&1
10 PRINT "Start"
20 GOTO 40
30 PRINT "Skip this"
40 PRINT "End"
RUN
END
EOF
grep -q "Start" test4.out && grep -q "End" test4.out && ! grep -q "Skip this" test4.out && echo "✓ PASS" || echo "✗ FAIL"

# Test 5: IF/THEN
echo "Test 5: IF/THEN conditional"
cat << 'EOF' | ./basic > test5.out 2>&1
10 LET A = 5
20 IF A = 5 THEN PRINT "A is 5"
30 IF A = 10 THEN PRINT "A is 10"
RUN
END
EOF
grep -q "A is 5" test5.out && ! grep -q "A is 10" test5.out && echo "✓ PASS" || echo "✗ FAIL"

# Clean up
rm -f test*.out

echo
echo "=== Test Summary ==="
echo "Basic functionality tests completed."
echo "For interactive testing, run: ./basic"
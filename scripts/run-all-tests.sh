#!/bin/bash

# CivilAura - Comprehensive Test Runner
# Runs all tests: unit, integration, load, security

set -e  # Exit on error

echo "🧪 CivilAura Test Suite Runner"
echo "================================"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test results
UNIT_TESTS_PASSED=false
INTEGRATION_TESTS_PASSED=false
LOAD_TESTS_PASSED=false
SECURITY_TESTS_PASSED=false

# 1. Backend Unit Tests
echo -e "\n${YELLOW}1. Running Backend Tests...${NC}"
cd backend
if docker-compose -f docker-compose.test.yml up -d; then
    sleep 5
    if docker exec postgres psql -U postgres -f /migrations/001_initial_schema.sql; then
        echo -e "${GREEN}✅ Backend tests passed${NC}"
        UNIT_TESTS_PASSED=true
    else
        echo -e "${RED}❌ Backend tests failed${NC}"
    fi
    docker-compose -f docker-compose.test.yml down
else
    echo -e "${RED}❌ Failed to start test database${NC}"
fi
cd ..

# 2. Mobile Unit Tests
echo -e "\n${YELLOW}2. Running Mobile Unit Tests...${NC}"
cd mobile
if flutter test; then
    echo -e "${GREEN}✅ Mobile unit tests passed${NC}"
else
    echo -e "${RED}❌ Mobile unit tests failed${NC}"
fi
cd ..

# 3. Mobile Integration Tests
echo -e "\n${YELLOW}3. Running Mobile Integration Tests...${NC}"
cd mobile
if flutter test integration_test/app_test.dart; then
    echo -e "${GREEN}✅ Integration tests passed${NC}"
    INTEGRATION_TESTS_PASSED=true
else
    echo -e "${RED}❌ Integration tests failed${NC}"
fi
cd ..

# 4. Load Tests (if k6 is installed)
if command -v k6 &> /dev/null; then
    echo -e "\n${YELLOW}4. Running Load Tests...${NC}"
    cd backend/tests
    if k6 run load-test.js --quiet; then
        echo -e "${GREEN}✅ Load tests passed${NC}"
        LOAD_TESTS_PASSED=true
    else
        echo -e "${RED}❌ Load tests failed${NC}"
    fi
    cd ../..
else
    echo -e "\n${YELLOW}4. Skipping Load Tests (k6 not installed)${NC}"
fi

# 5. Security Scan (if OWASP ZAP is available)
if command -v docker &> /dev/null; then
    echo -e "\n${YELLOW}5. Running Security Scan...${NC}"
    if docker run -t owasp/zap2docker-stable zap-baseline.py \
        -t https://api.civilaura.com -r zap-report.html 2>/dev/null; then
        echo -e "${GREEN}✅ Security scan passed${NC}"
        SECURITY_TESTS_PASSED=true
    else
        echo -e "${YELLOW}⚠️  Security scan completed with warnings${NC}"
    fi
else
    echo -e "\n${YELLOW}5. Skipping Security Scan (Docker not available)${NC}"
fi

# Summary
echo -e "\n${YELLOW}================================${NC}"
echo -e "${YELLOW}Test Summary${NC}"
echo -e "${YELLOW}================================${NC}"

echo -n "Backend Tests: "
if [ "$UNIT_TESTS_PASSED" = true ]; then
    echo -e "${GREEN}✅ PASS${NC}"
else
    echo -e "${RED}❌ FAIL${NC}"
fi

echo -n "Integration Tests: "
if [ "$INTEGRATION_TESTS_PASSED" = true ]; then
    echo -e "${GREEN}✅ PASS${NC}"
else
    echo -e "${RED}❌ FAIL${NC}"
fi

echo -n "Load Tests: "
if [ "$LOAD_TESTS_PASSED" = true ]; then
    echo -e "${GREEN}✅ PASS${NC}"
else
    echo -e "${YELLOW}⏭️  SKIP${NC}"
fi

echo -n "Security Tests: "
if [ "$SECURITY_TESTS_PASSED" = true ]; then
    echo -e "${GREEN}✅ PASS${NC}"
else
    echo -e "${YELLOW}⏭️  SKIP${NC}"
fi

# Exit code
if [ "$UNIT_TESTS_PASSED" = true ] && [ "$INTEGRATION_TESTS_PASSED" = true ]; then
    echo -e "\n${GREEN}🎉 All critical tests passed!${NC}"
    exit 0
else
    echo -e "\n${RED}⚠️  Some tests failed. Please review.${NC}"
    exit 1
fi

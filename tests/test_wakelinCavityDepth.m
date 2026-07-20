function tests = test_wakelinCavityDepth
%TEST_WAKELINCAVITYDEPTH Unit tests for wakelinCavityDepth.
    tests = functiontests(localfunctions);
end

function setupOnce(testCase)
    sourcePath = fullfile(fileparts(mfilename('fullpath')), '..', 'src');
    testCase.TestData.SourcePath = sourcePath;
    addpath(sourcePath);
end

function teardownOnce(testCase)
    rmpath(testCase.TestData.SourcePath);
end

function testZeroMomentumReturnsZeroDepth(testCase)
    [Hj, Hj_over_h, rhsValue] = wakelinCavityDepth(0.1, 0, 1000, 9.81, 1);

    verifyEqual(testCase, rhsValue, 0, 'AbsTol', 1e-14);
    verifyEqual(testCase, Hj_over_h, 0, 'AbsTol', 1e-14);
    verifyEqual(testCase, Hj, 0, 'AbsTol', 1e-14);
end

function testDefaultK2MatchesExplicitK2(testCase)
    [HjDefault, HjOverHDefault, rhsDefault] = wakelinCavityDepth(0.1, 2.5, 7850, 9.81, 1);
    [HjExplicit, HjOverHExplicit, rhsExplicit] = wakelinCavityDepth(0.1, 2.5, 7850, 9.81, 1, 6.4);

    verifyEqual(testCase, HjDefault, HjExplicit, 'RelTol', 1e-13);
    verifyEqual(testCase, HjOverHDefault, HjOverHExplicit, 'RelTol', 1e-13);
    verifyEqual(testCase, rhsDefault, rhsExplicit, 'RelTol', 1e-13);
end

function testDepthIncreasesWithMomentumFlux(testCase)
    [HjLow, HjOverHLow] = wakelinCavityDepth(0.1, 1.0, 7850, 9.81, 1);
    [HjHigh, HjOverHHigh] = wakelinCavityDepth(0.1, 2.0, 7850, 9.81, 1);

    verifyGreaterThan(testCase, HjHigh, HjLow);
    verifyGreaterThan(testCase, HjOverHHigh, HjOverHLow);
end

function testCubicResidualIsSmall(testCase)
    [~, Hj_over_h, rhsValue] = wakelinCavityDepth(0.1, 2.5, 7850, 9.81, 1, 6.4);
    residual = Hj_over_h * (1 + Hj_over_h)^2 - rhsValue;

    verifyEqual(testCase, residual, 0, 'AbsTol', 1e-12);
end

function testInvalidInputsThrow(testCase)
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0, 1, 1000, 9.81, 1));
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0.1, -1, 1000, 9.81, 1));
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0.1, 1, -1000, 9.81, 1));
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0.1, 1, 1000, Inf, 1));
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0.1, 1, 1000, 9.81, -1));
    verifyFunctionThrows(testCase, @() wakelinCavityDepth(0.1, 1, 1000, 9.81, 1, 0));
end

function verifyFunctionThrows(testCase, functionHandle)
    didThrow = false;

    try
        functionHandle();
    catch
        didThrow = true;
    end

    verifyTrue(testCase, didThrow);
end


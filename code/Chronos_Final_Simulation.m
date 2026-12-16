%% ECSE 4560: Chronos Time-of-Flight Simulation
% Brianna Martinez and Sameya Khan
%
% Simplified synthetic single-path reproduction of the phase/ToF
% estimation principle in Chronos, NSDI 2016, Section 3 and Figure 2.
%
% Experiment 1: Reproduction of Chronos Figure 2
% Experiment 2: Distance validation
% Experiment 3: Single vs. multi-frequency estimation
% Experiment 4: Combined phase noise and frequency count analysis
%
% No physical WiFi hardware or measured CSI is used.

clear; close all; clc;
rng(2026,'twister');

%% General Simulation Parameters

plotFolder = fullfile(pwd,'Chronos_MATLAB_Plots');

if ~exist(plotFolder,'dir')
    mkdir(plotFolder);
end

c = 299792458;

freqGHz = [2.412; 2.462; 5.180; 5.300; 5.825];

fLabels = arrayfun(@(f) sprintf('%.3f GHz',f), ...
    freqGHz,'UniformOutput',false);

tauGridNs = 0:0.002:6;

% Presentation colors
blue = [0.00 0.45 0.74];
orange = [0.85 0.33 0.10];
purple = [0.49 0.18 0.56];
green = [0.20 0.60 0.30];
navy = [0.16 0.21 0.54];
pink = [0.84 0.18 0.44];

fprintf('Number of candidate delays: %d\n',numel(tauGridNs));

%% Experiment 1: Reproduction of Chronos Figure 2

trueDistanceM = 0.6;

trueToFNs = trueDistanceM/c*1e9;

measuredPhaseRad = angle( ...
    exp(-1i*2*pi*freqGHz*trueToFNs));

fig1 = figure('Color','w', ...
    'Position',[100 100 1200 600]);

hold on;

colors = lines(numel(freqGHz));

for i = 1:numel(freqGHz)

    integers = 0:100;

    candidatesNs = ...
        (2*pi*integers - measuredPhaseRad(i)) ...
        / (2*pi*freqGHz(i));

    candidatesNs = candidatesNs( ...
        candidatesNs >= 0 & candidatesNs <= 3);

    plot(candidatesNs, ...
        i*ones(size(candidatesNs)), ...
        'LineStyle','none', ...
        'Marker','|', ...
        'MarkerSize',22, ...
        'LineWidth',2, ...
        'Color',colors(i,:));

end

% Highlight actual propagation delay
plot([trueToFNs trueToFNs], ...
    [0.6 5.4], ...
    'k--','LineWidth',2.5);

text(trueToFNs,5.65, ...
    sprintf('True ToF = %.4f ns',trueToFNs), ...
    'HorizontalAlignment','center', ...
    'FontWeight','bold', ...
    'FontSize',13);

set(gca, ...
    'YTick',1:numel(freqGHz), ...
    'YTickLabel',fLabels, ...
    'FontSize',13);

ylim([0.5 5.9]);
xlim([0 3]);

grid on;

xlabel('Candidate Time-of-Flight (ns)');
ylabel('WiFi Frequency');

title('Time-of-Flight Candidate Solutions');

print(fig1, ...
    fullfile(plotFolder,'Figure1_ToF_Candidates.png'), ...
    '-dpng','-r300');

% Estimate propagation delay and distance
estimatedToFNs = estimateToFNs( ...
    freqGHz,measuredPhaseRad,tauGridNs);

estimatedDistanceM = c*estimatedToFNs*1e-9;

fprintf('\n=== Experiment 1: Chronos Reproduction ===\n');

fprintf('True distance: %.6f m\n',trueDistanceM);

fprintf('True ToF: %.6f ns\n',trueToFNs);

fprintf('Estimated distance: %.6f m\n', ...
    estimatedDistanceM);

fprintf('Estimated ToF: %.6f ns\n',estimatedToFNs);

fprintf('Absolute ToF error: %.6f ns\n', ...
    abs(estimatedToFNs-trueToFNs));

fprintf('Absolute distance error: %.5f cm\n', ...
    100*abs(estimatedDistanceM-trueDistanceM));


%% Experiment 2: Distance Validation

distancesM = 0.3:0.3:1.5;

noiseStdRad = 0.10;

numTrials = 100;

idealDistanceM = zeros(size(distancesM));

medianNoisyDistanceM = zeros(size(distancesM));

medianAbsNoisyErrorCm = zeros(size(distancesM));

for k = 1:numel(distancesM)

    trueNs = distancesM(k)/c*1e9;

    idealPhase = angle( ...
        exp(-1i*2*pi*freqGHz*trueNs));

    idealEstimateNs = estimateToFNs( ...
        freqGHz,idealPhase,tauGridNs);

    idealDistanceM(k) = c*idealEstimateNs*1e-9;

    noisyDistances = zeros(1,numTrials);

    for trial = 1:numTrials

        noisyPhase = angle(exp(1i*(idealPhase + ...
            noiseStdRad*randn(size(idealPhase)))));

        estimatedNs = estimateToFNs( ...
            freqGHz,noisyPhase,tauGridNs);

        noisyDistances(trial) = c*estimatedNs*1e-9;

    end

    medianNoisyDistanceM(k) = median(noisyDistances);

    medianAbsNoisyErrorCm(k) = ...
        100*median(abs(noisyDistances-distancesM(k)));

end

%% Figure 2: Improved Distance Validation Plot

fig2 = figure('Color','w', ...
    'Position',[100 80 1200 760]);

% ---------------- TOP PLOT ----------------

subplot(2,1,1);

hold on;

% Perfect agreement reference line
p1 = plot(distancesM,distancesM, ...
    'k--', ...
    'LineWidth',2);

% Ideal simulation: large open orange circles
p2 = plot(distancesM,idealDistanceM, ...
    'o', ...
    'Color',orange, ...
    'LineWidth',2.5, ...
    'MarkerSize',13, ...
    'MarkerFaceColor','none');

% Noisy simulation: smaller filled purple squares
p3 = plot(distancesM,medianNoisyDistanceM, ...
    's', ...
    'Color',purple, ...
    'LineWidth',1.5, ...
    'MarkerSize',6, ...
    'MarkerFaceColor',purple);

grid on;

xlabel('Actual Distance (m)');
ylabel('Estimated Distance (m)');

title('Estimated vs. Actual Distance');

legend([p1 p2 p3], ...
    'Perfect Agreement', ...
    'Ideal Simulation', ...
    'Median with Phase Noise', ...
    'Location','northwest');

xticks(distancesM);

xlim([0.2 1.6]);
ylim([0 1.6]);

set(gca,'FontSize',13);

% ---------------- BOTTOM PLOT ----------------

subplot(2,1,2);

% Convert centimeters to millimeters
medianAbsNoisyErrorMm = 10*medianAbsNoisyErrorCm;

b = bar(distancesM,medianAbsNoisyErrorMm,0.50);

b.FaceColor = blue;
b.EdgeColor = navy;

grid on;

xlabel('Actual Distance (m)');
ylabel('Median Absolute Error (mm)');

title(sprintf( ...
    'Distance Error with Phase Noise (\\sigma = %.2f rad, %d trials)', ...
    noiseStdRad,numTrials));

xticks(distancesM);

xlim([0.2 1.6]);

upperLimit = max( ...
    1.25*max(medianAbsNoisyErrorMm),0.05);

ylim([0 upperLimit]);

% Add numerical values above each bar
for k = 1:numel(distancesM)

    text(distancesM(k), ...
        medianAbsNoisyErrorMm(k)+0.025*upperLimit, ...
        sprintf('%.3f',medianAbsNoisyErrorMm(k)), ...
        'HorizontalAlignment','center', ...
        'FontSize',12, ...
        'FontWeight','bold');

end

set(gca,'FontSize',13);

print(fig2, ...
    fullfile(plotFolder,'Figure2_Distance_Validation.png'), ...
    '-dpng','-r300');

fprintf('\n=== Experiment 2: Distance Validation ===\n');

fprintf('Distance(m)   Ideal(m)   NoisyMedian(m)   Error(mm)\n');

for k = 1:numel(distancesM)

    fprintf('%10.3f %12.6f %15.6f %12.4f\n', ...
        distancesM(k), ...
        idealDistanceM(k), ...
        medianNoisyDistanceM(k), ...
        medianAbsNoisyErrorMm(k));

end


%% Experiment 3: Single vs. Multi-Frequency Estimation

shortGridNs = 0:0.002:3;

predictedPhase = -2*pi*(freqGHz*shortGridNs);

phaseResidual = bsxfun(@minus, ...
    predictedPhase,measuredPhaseRad);

allFreqScore = mean(cos(phaseResidual),1);

oneFreqScore = cos(phaseResidual(1,:));

fig3 = figure('Color','w', ...
    'Position',[100 100 1200 600]);

hold on;

% Single-frequency score
p1 = plot(shortGridNs,oneFreqScore, ...
    'Color',blue, ...
    'LineWidth',1.8);

% Five-frequency score
p2 = plot(shortGridNs,allFreqScore, ...
    'Color',orange, ...
    'LineWidth',2.5);

% Highlight true ToF
p3 = plot([trueToFNs trueToFNs], ...
    [-1.05 1.22], ...
    'k--','LineWidth',2.8);

% Highlight estimated peak
[peakScore,peakIndex] = max(allFreqScore);

plot(shortGridNs(peakIndex),peakScore, ...
    'ko', ...
    'MarkerSize',10, ...
    'MarkerFaceColor','k', ...
    'HandleVisibility','off');

% Label true ToF
text(trueToFNs,1.12, ...
    sprintf('True ToF = %.3f ns',trueToFNs), ...
    'HorizontalAlignment','center', ...
    'FontWeight','bold', ...
    'FontSize',14, ...
    'BackgroundColor','w', ...
    'Margin',3);

grid on;

xlim([0 3]);
ylim([-1.05 1.22]);

xlabel('Candidate Time-of-Flight (ns)');
ylabel('Phase Consistency Score');

title('Single-Frequency vs. Multi-Frequency Estimation');

legend([p1 p2 p3], ...
    'Single Frequency (2.412 GHz)', ...
    'Five Frequencies', ...
    'True ToF', ...
    'Location','southwest');

set(gca,'FontSize',13);

print(fig3, ...
    fullfile(plotFolder, ...
    'Figure3_Single_vs_Multi_Baseline.png'), ...
    '-dpng','-r300');


%% Experiment 4: Combined Phase Noise and Frequency Count

% Independent reproducible noise draws for this experiment
rng(2026,'twister');

noiseStdValuesRad = [0 0.1 0.3 0.5 0.8];

frequencyCounts = [2 3 4 5];

numTrials = 100;

numDistances = numel(distancesM);

numFrequencies = numel(freqGHz);

% Store median errors for each experimental condition
medianPooledErrorCm = zeros( ...
    numel(noiseStdValuesRad), ...
    numel(frequencyCounts));

% Generate shared Gaussian noise draws.
% The same underlying noise samples are used when comparing
% different frequency combinations and noise levels.

sharedNoise = randn( ...
    numFrequencies,numTrials,numDistances);

fprintf('\n=== Experiment 4: Phase Noise and Frequency Count ===\n');

% Test each frequency count
for fIdx = 1:numel(frequencyCounts)

    K = frequencyCounts(fIdx);

    % Generate every possible combination of K frequencies
    frequencyCombinations = nchoosek(1:numFrequencies,K);

    numCombinations = size(frequencyCombinations,1);

    fprintf('Testing %d frequencies: %d combinations\n', ...
        K,numCombinations);

    % Test each phase-noise level
    for s = 1:numel(noiseStdValuesRad)

        sigma = noiseStdValuesRad(s);

        totalTrials = ...
            numCombinations*numDistances*numTrials;

        pooledErrorsCm = zeros(1,totalTrials);

        errorIndex = 1;

        % Test all frequency combinations
        for combo = 1:numCombinations

            selectedIndices = ...
                frequencyCombinations(combo,:);

            selectedFreqGHz = freqGHz(selectedIndices);

            % Precalculate candidate phase angles
            candidateAngles = ...
                2*pi*(selectedFreqGHz(:)*tauGridNs);

            candidateCos = cos(candidateAngles);
            candidateSin = sin(candidateAngles);

            % Test each distance
            for dIdx = 1:numDistances

                actualDistance = distancesM(dIdx);

                actualToFNs = actualDistance/c*1e9;

                idealPhase = angle(exp( ...
                    -1i*2*pi*selectedFreqGHz*actualToFNs));

                % Use shared random phase perturbations
                phasePerturbation = sigma* ...
                    sharedNoise(selectedIndices,:,dIdx);

                noisyPhases = angle(exp(1i* ...
                    bsxfun(@plus,idealPhase,phasePerturbation)));

                % Evaluate all 100 trials using the same
                % phase-consistency estimator.
                %
                % This matrix formulation is equivalent to:
                % mean(cos(phi + 2*pi*f*t))

                scores = ...
                    (cos(noisyPhases).' * candidateCos ...
                    - sin(noisyPhases).' * candidateSin)/K;

                % Find highest-scoring delay in each trial
                [~,bestIndices] = max(scores,[],2);

                estimatedDelaysNs = tauGridNs(bestIndices);

                % Convert estimated delays into distances
                estimatedDistances = ...
                    c*estimatedDelaysNs*1e-9;

                % Calculate absolute distance errors
                trialErrorsCm = ...
                    100*abs(estimatedDistances-actualDistance);

                % Save errors for pooled median calculation
                pooledErrorsCm( ...
                    errorIndex:errorIndex+numTrials-1) = ...
                    trialErrorsCm(:).';

                errorIndex = errorIndex+numTrials;

            end

        end

        % Median across all combinations, distances and trials
        medianPooledErrorCm(s,fIdx) = ...
            median(pooledErrorsCm);

    end

end


%% Figure 4: Phase Noise and Frequency Count Comparison

fig4 = figure('Color','w', ...
    'Position',[100 100 1200 650]);

hold on;

p1 = plot(noiseStdValuesRad, ...
    medianPooledErrorCm(:,1), ...
    '-o', ...
    'Color',blue, ...
    'LineWidth',2.5, ...
    'MarkerSize',9, ...
    'MarkerFaceColor',blue);

p2 = plot(noiseStdValuesRad, ...
    medianPooledErrorCm(:,2), ...
    '-s', ...
    'Color',orange, ...
    'LineWidth',2.5, ...
    'MarkerSize',9, ...
    'MarkerFaceColor',orange);

p3 = plot(noiseStdValuesRad, ...
    medianPooledErrorCm(:,3), ...
    '-^', ...
    'Color',green, ...
    'LineWidth',2.5, ...
    'MarkerSize',9, ...
    'MarkerFaceColor',green);

p4 = plot(noiseStdValuesRad, ...
    medianPooledErrorCm(:,4), ...
    '-d', ...
    'Color',purple, ...
    'LineWidth',2.5, ...
    'MarkerSize',9, ...
    'MarkerFaceColor',purple);

grid on;

xlabel('Phase Noise Standard Deviation (rad)');

ylabel('Pooled Median Absolute Distance Error (cm)');

title('Impact of Phase Noise and Frequency Count');

legend([p1 p2 p3 p4], ...
    '2 Frequencies', ...
    '3 Frequencies', ...
    '4 Frequencies', ...
    '5 Frequencies', ...
    'Location','northwest');

xticks(noiseStdValuesRad);

xlim([0 0.82]);

ylim([0 max(1,1.15*max(medianPooledErrorCm(:)))]);

set(gca,'FontSize',14);

print(fig4, ...
    fullfile(plotFolder, ...
    'Figure4_Phase_Noise_Frequency_Count.png'), ...
    '-dpng','-r300');


%% Print Experiment 4 Numerical Results

resultsTable = table( ...
    noiseStdValuesRad(:), ...
    medianPooledErrorCm(:,1), ...
    medianPooledErrorCm(:,2), ...
    medianPooledErrorCm(:,3), ...
    medianPooledErrorCm(:,4), ...
    'VariableNames', ...
    {'PhaseNoise_rad', ...
     'TwoFreq_cm', ...
     'ThreeFreq_cm', ...
     'FourFreq_cm', ...
     'FiveFreq_cm'});

fprintf('\nPooled Median Absolute Distance Error (cm):\n');

disp(resultsTable);

% Save results as CSV
writetable(resultsTable, ...
    fullfile(plotFolder,'Frequency_Noise_Results.csv'));

% Save numerical results for reproducibility
save(fullfile(plotFolder,'Chronos_Results.mat'), ...
    'trueDistanceM', ...
    'trueToFNs', ...
    'estimatedToFNs', ...
    'estimatedDistanceM', ...
    'distancesM', ...
    'idealDistanceM', ...
    'medianNoisyDistanceM', ...
    'medianAbsNoisyErrorCm', ...
    'medianAbsNoisyErrorMm', ...
    'frequencyCounts', ...
    'noiseStdValuesRad', ...
    'medianPooledErrorCm', ...
    'freqGHz', ...
    'tauGridNs', ...
    'numTrials', ...
    'sharedNoise');

fprintf('\nAll experiments completed.\n');

fprintf('Plots and results exported to:\n%s\n',plotFolder);


%% Helper Function: Multi-Frequency Phase-Consistency Estimator

function estimatedNs = estimateToFNs( ...
    frequenciesGHz,phaseRad,searchGridNs)

    predictedPhase = ...
        -2*pi*(frequenciesGHz(:)*searchGridNs(:).');

    residual = bsxfun(@minus, ...
        predictedPhase,phaseRad(:));

    score = mean(cos(residual),1);

    [~,bestIndex] = max(score);

    estimatedNs = searchGridNs(bestIndex);

end

function sim_eerrl(nNodes, nRounds, seed, e0)
% SIM_EERRL  Simple MATLAB simulation of EER-RL with linear, sine, and
% quadratic residual-energy mappings (EER-RL, SEER-RL, QEER-RL).
%
% Simplified model for illustration; it is not the implementation used to
% produce the results in the paper, so the numbers will differ.
%
% Usage:
%   sim_eerrl                  % 100 nodes, 5000 rounds, seed 1, 2 J
%   sim_eerrl(50, 3000, 2)     % 50 nodes, 3000 rounds, seed 2

if nargin < 1, nNodes = 100; end
if nargin < 2, nRounds = 5000; end
if nargin < 3, seed = 1; end
if nargin < 4, e0 = 2.0; end

names = {'EER-RL (linear)', 'SEER-RL (sine)', 'QEER-RL (quadratic)'};
maps  = {@(e) e, @(e) sin(pi*e/2), @(e) e.^2};

figure('Position', [100 100 1100 400]);
for m = 1:numel(maps)
    [alive, en] = run_one(maps{m}, nNodes, nRounds, seed, e0);
    fnd = find(alive < nNodes, 1);
    if isempty(fnd), fnd = nRounds; end
    fprintf('%-22s FND=%5d  alive@end=%3d  mean alive=%6.1f  mean energy/round=%.4f J\n', ...
        names{m}, fnd, alive(end), mean(alive), mean(en(en > 0)));
    subplot(1,2,1); plot(alive, 'LineWidth', 1.2); hold on;
    subplot(1,2,2); plot(en, 'LineWidth', 0.6); hold on;
end
subplot(1,2,1); grid on; xlabel('Round'); ylabel('Operating nodes');
title('Node survival'); legend(names, 'Location', 'northeast');
subplot(1,2,2); grid on; xlabel('Round'); ylabel('Energy (J)');
title('Energy per round'); legend(names, 'Location', 'northeast');
print('-dpng', '-r150', 'sim_result_matlab.png');
fprintf('Saved figure: sim_result_matlab.png\n');
end


function [aliveHist, energyHist] = run_one(phi, n, rounds, seed, e0)
% radio model (first-order)
Eelec = 50e-9; Eamp = 100e-12; Eda = 5e-9; K = 4000;
eTx = @(d) Eelec*K + Eamp*K*d.^2;
eRx = Eelec*K;

side = 100; rRange = 20; w = 0.5; eta = 1.0; beta = 0.95; pCH = 0.05;

if exist('rng', 'file'), rng(seed); else, rand('seed', seed); end %#ok<RAND>
pos  = side * rand(n, 2);
sink = [side/2, side/2];
dSink = sqrt(sum((pos - sink).^2, 2));
dNN = sqrt((pos(:,1) - pos(:,1)').^2 + (pos(:,2) - pos(:,2)').^2);
hops = max(1, ceil(dSink / rRange));

energy = e0 * ones(n, 1);
eLo = 0; eHi = e0;                                   % normalization bounds
% reward takes the current energy vector (MATLAB closures capture by value)
reward = @(E, idx) w * phi(min(max((E(idx) - eLo) / (eHi - eLo), 0), 1)) ...
                   + (1 - w) ./ hops(idx);

V = reward(energy, (1:n)');                  % initial routing values
aliveHist  = zeros(rounds, 1);
energyHist = zeros(rounds, 1);

for t = 1:rounds
    ids = find(energy > 0);
    if isempty(ids), break; end
    eStart = sum(energy);

    % --- cluster-head selection: highest current reward among alive nodes ---
    nCH = max(1, round(pCH * numel(ids)));
    [~, ord] = sort(reward(energy, ids), 'descend');
    order = ids(ord);
    chs = [];
    for i = order'
        if isempty(chs) || all(dNN(i, chs) > rRange/2)
            chs(end+1) = i; %#ok<AGROW>
        end
        if numel(chs) == nCH, break; end
    end

    % --- members join nearest CH ---
    members = setdiff(ids, chs); members = members(:);
    if ~isempty(members)
        [~, k] = min(dNN(members, chs), [], 2);
        nearest = chs(k);
        nearest = nearest(:);
        energy(members) = energy(members) - eTx(dNN(sub2ind([n n], members, nearest)));
        load = accumarray(nearest, 1, [n 1]);
        energy = energy - load * (eRx + Eda*K);
    end

    % --- CHs forward to sink, directly or via a CH closer to sink ---
    for c = chs
        cand = chs(dSink(chs) < dSink(c) & dNN(c, chs)' <= rRange);
        cand = cand(energy(cand) > 0);
        if ~isempty(cand)
            [~, j] = max(V(cand));
            nxt = cand(j);
            energy(c)   = energy(c)   - eTx(dNN(c, nxt));
            energy(nxt) = energy(nxt) - eRx;
            future = V(nxt);
        else
            energy(c) = energy(c) - eTx(dSink(c));
            future = 0;
        end
        % Q-learning style update of the routing value
        V(c) = (1 - eta) * V(c) + eta * (reward(energy, c) + beta * future);
    end

    % members refresh their value from current energy
    V(members) = reward(energy, members);
    energy = max(energy, 0);
    V(energy <= 0) = -100;                           % exclude depleted nodes

    aliveHist(t)  = sum(energy > 0);
    energyHist(t) = eStart - sum(energy);
end
end

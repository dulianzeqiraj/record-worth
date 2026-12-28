function [e,kappa] = wo_corrected(f)
% Real mean square error expected from the numbers of the members alone.
kappa = 1/(1 - f.d/(f.N - 1));
e = (1 + 1/f.N)*kappa^2*(f.claimed - f.a*f.noise) + f.noise;
end

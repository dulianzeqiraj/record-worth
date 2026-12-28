function e = wo_repeated(G,z,r)
% Square errors of N updates with a noise factor, each tested on the member left out.
% The factor is chosen again by cross-validation among the other N - 1 members every
% time. The mean effect of the instrument errors (variance r) is included.
N = numel(z);  e = zeros(N,1);
for j = 1:N
    in = [1:j-1, j+1:N];
    a = wo_factor(G(in,:),z(in),r,wo_factors());
    f = wo_fit(G(in,:),z(in),r,a);
    e(j) = (z(j) - f.zm - ((G(j,:) - f.gm)./f.scale)*f.gain)^2 + f.noise;
end
end

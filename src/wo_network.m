function s = wo_network(p,work,N,draws)
% One to six loggers with monthly mean levels, chosen one after the other among
% 320 cells by the apparent error of N members. Rows of the results: number of
% loggers. Columns of s.worth:
%   1 apparent      2 real
%   3 cross-validated, the choice repeated for every group left out
%   4 cross-validated, the choice kept
%   5 real, with the noise factor chosen by cross-validation
%   6 worth of the same loggers with an infinite ensemble
q = 12;  K = 6;  parts = 10;                              % values of a record, loggers, groups left out
r = p.noise^2/4;                                          % a monthly mean contains at least four readings
a = wo_moments(p,work);
d = wo_load(p,work);  map = d.map;  z = d.goal;  clear d
m = wo_sample(p.runs,N,10*N + 1000 + (1:draws),p.first + 8);
o = zeros(draws,K,6);  e0 = zeros(draws,4);  s.sites = zeros(draws,K);
group = ceil((1:N)'*parts/N);
for i = 1:draws
    G = double(map(m(:,i),:,:));  y = z(m(:,i));
    [t,claimed] = wo_choose(G,y,r,K);
    s.sites(i,:) = t;
    e = zeros(N,K);  prior = zeros(N,1);
    for g = 1:parts
        out = group == g;  in = ~out;
        u = wo_choose(G(in,:,:),y(in),r,K);
        prior(out) = (y(out) - mean(y(in))).^2;
        for k = 1:K
            X = reshape(G(:,:,u(1:k)),N,[]);
            f = wo_fit(X(in,:),y(in),r*ones(1,q*k));
            e(out,k) = (y(out) - f.zm - ((X(out,:) - f.gm)./f.scale)*f.gain).^2 + f.noise;
        end
    end
    v = var(y);
    e0(i,:) = [v, a.s2 + (mean(y) - a.zm)^2, mean(prior), N/(N - 1)*v];
    for k = 1:K
        X = reshape(G(:,:,t(1:k)),N,[]);  R = r*ones(1,q*k);
        j = reshape((t(1:k) - 1)*q + (1:q)',1,[]);        % rows of the chosen loggers in the covariance
        f = wo_fit(X,y,R);
        o(i,k,1) = claimed(k)*v;
        o(i,k,2) = wo_truth(f,a.C(j,j),a.c(j),a.s2,a.gm(j),a.zm);
        o(i,k,3) = mean(e(:,k));
        o(i,k,4) = mean(wo_leftout(X,y,R));
        f = wo_fit(X,y,R,wo_factor(X,y,R,wo_factors()));
        o(i,k,5) = wo_truth(f,a.C(j,j),a.c(j),a.s2,a.gm(j),a.zm);
        o(i,k,6) = a.s2 - a.c(j)'*((a.C(j,j) + diag(R))\a.c(j));
    end
end
s.members = N;  s.draws = draws;  s.loggers = 1:K;
b = mean(e0,1);  b = [b(1) b(2) b(3) b(4) b(2) a.s2];
s.worth = 1 - reshape(mean(o,1),K,6)./(ones(K,1)*b);
end

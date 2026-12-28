function s = wo_instrument(p,work,k,draws)
% Worth of the weekly record of one instrument of the simulated aquifers when it is
% computed with small ensembles.
%   k  1 logger 1.2 km from the sea, 2 eight loggers, 3 tide gauge, 4 rain gauge
% Worth is 1 - error with the record/error without it. Columns of the results:
%   s.worth, s.spread   apparent, real, after the explicit correction, cross-validated
%                       (mean and spread of the draws)
%   s.law, s.first      apparent and real after the function wo_law, and its terms of
%                       first order (Eq. 7 of the article)
%   s.normal            apparent and real for members with a normal distribution
%   s.chosen            apparent, real, cross-validated with the noise factor that
%                       cross-validation chooses
%   s.screened          apparent and real without the values of weak correlation
d = wo_load(p,work);
z = d.goal;
switch k
    case 1, G = double(d.head(:,:,3));               r = p.noise^2*ones(1,52);
    case 2, G = double(reshape(d.head,p.runs,[]));   r = p.noise^2*ones(1,416);
    case 3, G = double(d.sea);                       r = p.seanoise^2*ones(1,52);
    case 4, G = double(d.rain);                      r = p.rainnoise^2*ones(1,52);
end
clear d
gm = mean(G,1);  zm = mean(z);  s2 = var(z);
C = (G - gm)'*(G - gm)/(p.runs - 1);
c = (G - gm)'*(z - zm)/(p.runs - 1);
s.curve_members = [15 20 30 50 70 100 150 200 300 400 700 1000 2000 4000];
for i = 1:numel(s.curve_members)
    N = s.curve_members(i);  q = wo_law(C,c,s2,r,N);
    s.curve(i,:) = 1 - [q.claimed/s2, q.real/((1 + 1/N)*s2)];
end
[V,D] = eig([C c; c' s2]);
L = V*diag(sqrt(max(diag(D),0)));
s.members = [50 100 200 400];  s.draws = draws;
for i = 1:4
    N = s.members(i);
    q = wo_law(C,c,s2,r,N);
    s.d = q.d;  s.exact = 1 - q.exact/s2;  s.kappa(i) = q.kappa;  s.t_over_dv = q.t/(q.d*q.exact);
    s.law(i,:) = 1 - [q.claimed/s2, q.real/((1 + 1/N)*s2)];
    s.first(i,:) = 1 - [q.first(1)/s2, q.first(2)/((1 + 1/N)*s2)];
    stream = 2000*k + 400*(i - 1);
    m = wo_sample(p.runs,N,stream + (1:draws),p.first + 7);
    o = zeros(draws,8);  w = zeros(draws,7);  b = zeros(draws,1);  v = zeros(draws,2);
    n = size(L,1);
    x = wo_seed(1:draws*n,p.first + 10*k + i);
    for j = 1:draws
        X = G(m(:,j),:);  y = z(m(:,j));
        f = wo_fit(X,y,r);
        o(j,:) = [f.claimed, f.prior, wo_truth(f,C,c,s2,gm,zm), s2 + (f.zm - zm)^2, ...
                  wo_corrected(f), (1 + 1/N)*f.prior, mean(wo_leftout(X,y,r)), N/(N - 1)*f.prior];
        [b(j),e] = wo_factor(X,y,r,wo_factors());
        f = wo_fit(X,y,r,b(j));
        w(j,1:4) = [f.claimed, wo_truth(f,C,c,s2,gm,zm), e, f.d];
        u = wo_screen(X,y);
        if any(u)
            f = wo_fit(X(:,u),y,r(u));
            w(j,5:6) = [f.claimed, wo_truth(f,C(u,u),c(u),s2,gm(u),zm)];
        else
            w(j,5:6) = o(j,[2 4]);
        end
        w(j,7) = sum(u);
        X = normal(x(:,(j - 1)*n + (1:n)),N)*L';
        f = wo_fit(X(:,1:end-1),X(:,end),r);
        v(j,:) = [f.claimed, wo_truth(f,C,c,s2,zeros(1,numel(c)),0)];
    end
    [s.worth(i,:),s.spread(i,:)] = wo_worth(o);
    s.worse(i) = mean(o(:,3) > o(:,4));
    s.chosen(i,:) = 1 - [sum(w(:,1))/sum(o(:,2)), sum(w(:,2))/sum(o(:,4)), sum(w(:,3))/sum(o(:,8))];
    s.factor(i) = median(b);  s.chosen_d(i) = mean(w(:,4));  s.chosen_worse(i) = mean(w(:,2) > o(:,4));
    s.screened(i,:) = 1 - [sum(w(:,5))/sum(o(:,2)), sum(w(:,6))/sum(o(:,4))];
    s.kept(i) = mean(w(:,7));
    s.normal(i,:) = 1 - [mean(v(:,1))/s2, mean(v(:,2))/((1 + 1/N)*s2)];
end
end
function x = normal(s,N)
% N rows of normal random numbers from the streams that start at the states s.
x = zeros(N,size(s,2));
for i = 1:N
    [x(i,:),s] = wo_rand(s);
end
x = -sqrt(2)*erfcinv(2*x);
end

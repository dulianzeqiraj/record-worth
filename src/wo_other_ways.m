function s = wo_other_ways(c,N,draws,nested,sd,first)
% Other ways to use the 52 weekly levels with N members, in the draws of the
% first field test. The result gives the worth of
%   s.monthly    12 monthly means in place of the weeks
%   s.screened   only the weeks that are correlated with the goal (see wo_screen)
%   s.nested     all weeks with the noise factor chosen by cross-validation; in the
%                first draws (number nested) this choice is also repeated for every
%                member left out
W = numel(unique(c.well));
u = wo_uniform(3*W,first + (1:draws),20261226);
month = ceil((1:52)*12/52);  A = zeros(52,12);
for i = 1:12, A(month==i,i) = 1/sum(month==i); end
r = sd^2*ones(1,52);  q = sd^2*sum(A.^2,1);
member = 1:N;  other = N+1:W;
o = zeros(draws,9);  e = zeros(nested,3);
for i = 1:draws
    k = wo_once(c,u(1:W,i));
    [~,j] = sort(u(W + (1:W),i));  k = k(j);
    z = c.goal(k);  G = c.record(k,:);  y = z(member);  X = G(member,:);
    f = wo_fit(X*A,y,q);
    o(i,1:3) = [f.claimed, wo_error(f,G(other,:)*A,z(other)), mean(wo_leftout(X*A,y,q))];
    v = wo_screen(X,y);
    if any(v)
        f = wo_fit(X(:,v),y,r(v));
        o(i,4:5) = [f.claimed, wo_error(f,G(other,v),z(other))];
    else
        o(i,4:5) = [f.prior, mean((z(other) - f.zm).^2)];
    end
    o(i,6) = sum(v);
    o(i,7:9) = [f.prior, mean((z(other) - f.zm).^2), N/(N - 1)*f.prior];
    if i <= nested
        [b,x] = wo_factor(X,y,r,wo_factors());
        f = wo_fit(X,y,r,b);
        e(i,:) = [wo_error(f,G(other,:),z(other)), x, mean(wo_repeated(X,y,r))];
    end
end
b = mean(o(:,7:9),1);
s.members = N;  s.draws = draws;  s.error = sd;
s.monthly = 1 - mean(o(:,1:3),1)./b;                        % apparent, real, cross-validated
s.screened = 1 - mean(o(:,4:5),1)./b(1:2);                  % apparent, real
s.kept = mean(o(:,6));
b = mean(o(1:nested,7:9),1);
s.nested_draws = nested;
s.nested = 1 - mean(e,1)./[b(2) b(3) b(3)];                 % real, cross-validated, the same with the choice repeated
end

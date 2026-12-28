function s = wo_first(G,Z,scale,r,d)
% Plans of one record for several users with equal weights, from a small ensemble.
% All candidates are compared, and every member is left out in turn. This is the
% same calculation as wo_share with one record, but fast enough for thousands of
% ensembles: the inverse matrix without a member follows from the one with it.
%   G      records (members by d values of every candidate, one after the other)
%   Z      goals (members by users);  scale  one over the variances of the goals
%   r      variance of the instrument error
% Plans: one for each user, smallest sum of the errors, smallest largest error.
%   record   candidate of every plan;  apparent  its errors (users by plans)
%   member   leave-one-out errors (members by users by plans)
[N,U] = size(Z);  n = size(G,2)/d;  g = N/(N - 1);
y = (Z - wo_middle_of(Z)).*sqrt(scale);
left = zeros(n,U);  less = zeros(N,n,U);  miss = less;
for c = 1:n
    a = G(:,(c-1)*d + (1:d));  a = a - wo_middle_of(a);
    A = a'*a;  h = a'*y;
    left(c,:) = (sum(y.^2,1) - sum(h.*((A + (N - 1)*r*eye(d))\h),1))/(N - 1);
    B = inv(A + (N - 2)*r*eye(d));  b = a*B;
    f = g./(1 - g*sum(b.*a,2));
    for u = 1:U
        t = h(:,u)' - g*a.*y(:,u);                      % covariances without the member
        k = t*B + f.*sum(t.*b,2).*b;                    % weights without the member
        less(:,c,u) = (sum(y(:,u).^2) - g*y(:,u).^2 - sum(t.*k,2))/(N - 2);
        miss(:,c,u) = g^2*(y(:,u) - sum(a.*k,2)).^2 + r*sum(k.^2,2);
    end
end
s.record = zeros(1,U+2);  s.apparent = zeros(U,U+2);  s.member = zeros(N,U,U+2);
for i = 1:U+2
    if i <= U
        v = left(:,i);  q = less(:,:,i);
    elseif i == U+1
        v = sum(left,2);  q = sum(less,3);
    else
        v = max(left,[],2);  q = max(less,[],3);
    end
    [~,s.record(i)] = min(v);  s.apparent(:,i) = left(s.record(i),:)';
    [~,c] = min(q,[],2);
    for u = 1:U, s.member(:,u,i) = miss((1:N)' + N*(c - 1) + N*n*(u - 1)); end
end
end

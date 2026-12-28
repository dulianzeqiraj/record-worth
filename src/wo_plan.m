function p = wo_plan(o,Z,w,weight,rule,most)
% Chooses records one after the other from the members of an ensemble.
%   o       records: G members by values, r error variance of every value,
%           block number of the record of every value, cost of every record
%   Z       members by goals, NaN for a gap
%   w       goals: user of every goal, scale weight of its square error
%   weight  weight of every user (zero: not considered)
%   rule    sum: smallest weighted sum of the apparent errors of the users
%           worst: smallest apparent error of the user who is served worst
%   most    largest total cost
% Every step takes the record with the largest gain for its cost. Results: record
% the chosen records in this order, left the apparent error of every user after
% every step (steps by users).
N = size(o.G,1);  U = numel(weight);  M = numel(o.cost);
A = (o.G - mean(o.G,1))./sqrt(o.r);
[~,Y] = wo_middle_of(Z);  Y = Y.*sqrt(w.scale);
part = zeros(numel(w.user),U);                         % sums the goals of every user
for u = 1:U, part(w.user == u,u) = 1/(N - 1); end
left = sum(Y.^2,1);
B = A;  p.record = zeros(1,0);  p.left = zeros(0,U);  spent = 0;
simple = numel(o.block) == M;
before = wo_total(left*part,weight,rule);
while true
    free = spent + o.cost <= most*(1 + 1e-12);
    free(p.record) = false;
    if ~any(free), break, end
    C = B'*Y;
    if simple
        d = sum(A.*B,1)' + N - 1;
        gain = (C.^2./d)*part;
    else
        gain = zeros(M,U);
        for j = find(free)
            m = o.block == j;
            R = chol(A(:,m)'*B(:,m) + (N - 1)*eye(sum(m)));
            gain(j,:) = sum((R'\C(m,:)).^2,1)*part;
        end
    end
    total = wo_total(left*part - gain,weight,rule);
    score = (before - total')./o.cost;
    score(~free) = -Inf;
    [~,j] = max(score);
    m = o.block == j;
    W = B(:,m)/chol(A(:,m)'*B(:,m) + (N - 1)*eye(sum(m)));
    left = left - sum((W'*Y).^2,1);
    B = B - W*(W'*A);
    spent = spent + o.cost(j);
    p.record(end+1) = j;
    p.left(end+1,:) = left*part;
    before = wo_total(p.left(end,:),weight,rule);
end
p.cost = cumsum(o.cost(p.record));
end

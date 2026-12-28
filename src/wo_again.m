function s = wo_again(o,w,draws,stream,first)
% Is the first record of a plan the choice of the user or of the years? In every
% draw the years are divided at random into two halves that share no year.
% s: how often the same record is chosen by one user in both halves, by two users
% in the same half and by two users in different halves.
Y = size(w.Z,1);  U = numel(w.name);  N = floor(Y/2);
pick = wo_sample(Y,2*N,stream,first);
q = o;  s = zeros(1,3);  other = ~eye(U);
for i = 1:draws
    a = zeros(2,U);
    for h = 1:2
        in = pick((h-1)*N + (1:N),i);
        q.G = o.G(in,:);
        for u = 1:U
            p = wo_plan(q,w.Z(in,:),w,double(1:U == u),'sum',1);
            a(h,u) = p.record(1);
        end
    end
    same = a(1,:) == a(1,:)';  both = a(2,:) == a(2,:)';  apart = a(1,:) == a(2,:)';
    s = s + [mean(a(1,:) == a(2,:)), (mean(same(other)) + mean(both(other)))/2, mean(apart(other))];
end
s = s/draws;
end

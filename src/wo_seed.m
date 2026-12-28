function s = wo_seed(k,first)
% States of the generator for the streams k (row vector of positive integers).
% They are drawn one after the other from a master stream that starts at the
% number first, so that a stream depends on its own number only.
persistent known state start
m = max(k);
if isempty(start) || start ~= first
    start = first;
    state = [first; 12345; 12345; first; 12345; 12345];
    for i = 1:20
        [u,state] = wo_rand(state);  %#ok<ASGLU>
    end
    known = zeros(6,0);
end
n = size(known,2);
if m > n
    v = zeros(6,m - n);
    for i = 1:numel(v)
        [u,state] = wo_rand(state);
        v(i) = floor(u*4294944000) + 1;
    end
    known = [known v];
end
s = known(:,k);
end

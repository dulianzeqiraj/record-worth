function t = wo_triples(x,y,least,u)
% Random triples of districts whose centres are at least so far apart. No district
% is used twice; districts without partners are left out.
%   x, y  centres;   least  smallest distance;   u  uniform random numbers, one each
% Every row of t gives the districts of the first, the second and the third user.
d = sqrt((x(:) - x(:)').^2 + (y(:) - y(:)').^2);
[~,o] = sort(u(:)');  free = true(size(o));  t = zeros(0,3);
for i = o
    if ~free(i), continue, end
    for a = o(free(o) & d(i,o) >= least)
        b = o(find(free(o) & d(i,o) >= least & d(a,o) >= least,1));
        if ~isempty(b)
            t(end+1,:) = [i a b];  free([i a b]) = false; %#ok<AGROW>
            break
        end
    end
end
end

function k = wo_once(c,u)
% One case for every well: the row of a year drawn at random. u holds one
% random number for each well of the list unique(c.well).
[~,~,g] = unique(c.well);
n = accumarray(g,1);
[~,o] = sort(g);                             % rows ordered by well
first = cumsum([0; n(1:end-1)]);
k = o(first + min(floor(u(:).*n) + 1,n));
end

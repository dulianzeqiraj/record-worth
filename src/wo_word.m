function s = wo_word(verdict)
% Words for the three statements on the price of sharing.
name = {'small cost shown','not decided','cost shown'};
s = name{verdict + 2};
end

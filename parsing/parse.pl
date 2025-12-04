%%%%%%%%%%%%%%%%%
% Your code here:
%%%%%%%%%%%%%%%%%

parse(X) :- lines(X, []).

% Grammar: Lines -> Line ; Lines | Line
lines(In, Out) :-
    line(In, Rest),
    Rest = [';' | Rest2],
    lines(Rest2, Out).
lines(In, Out) :-
    line(In, Out).

% Grammar: Line -> Num , Line | Num
line(In, Out) :-
    num(In, Rest),
    Rest = [',' | Rest2],
    line(Rest2, Out).
line(In, Out) :-
    num(In, Out).

% Grammar: Num -> Digit Num | Digit
% Note: The recursive clause is placed first to behave greedily (consume max digits)
num(In, Out) :-
    digit(In, Rest),
    num(Rest, Out).
num(In, Out) :-
    digit(In, Out).

% Grammar: Digit -> 0..9
digit([D|T], T) :-
    member(D, ['0','1','2','3','4','5','6','7','8','9']).
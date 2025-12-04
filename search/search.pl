%%%%%%%%%%%%%%%%%%%%%%
% Your code goes here:
%%%%%%%%%%%%%%%%%%%%%%

search(Actions) :-
    initial(Start),
    % BFS State: (CurrentNode, CurrentKeys, PathSoFar)
    % Visited State: (CurrentNode, CurrentKeys)
    bfs([(Start, [], [])], [(Start, [])], Actions).

% Base case: The agent is at the treasure location.
bfs([(Node, _, Actions)|_], _, Actions) :-
    treasure(Node).

% Recursive step: Expand the current state.
bfs([(Node, Keys, Path)|Queue], Visited, Actions) :-
    findall(
        (Next, NewKeys, NewPath),
        (
            % 1. Find a connected room (Checking BOTH open and locked doors)
            connected(Node, Next),
            
            % 2. Check if the door is passable (unlocked or have key)
            can_pass(Node, Next, Keys),
            
            % 3. Update keys if new ones are found at Next location
            collect_keys(Next, Keys, NewKeys),
            
            % 4. Record the move
            append(Path, [move(Node, Next)], NewPath),
            
            % 5. Ensure we haven't visited this exact state (Node + Keys) before
            \+ member((Next, NewKeys), Visited)
        ),
        Children
    ),
    % Update the visited list with new states to prevent cycles
    update_visited(Children, Visited, NewVisited),
    % Add new states to the end of the queue (BFS)
    append(Queue, Children, NewQueue),
    bfs(NewQueue, NewVisited, Actions).

% --- Helpers ---

% Helper: Defines a connection regardless of lock status
connected(A, B) :- door(A, B).
connected(A, B) :- door(B, A).
connected(A, B) :- locked_door(A, B, _).
connected(A, B) :- locked_door(B, A, _).

% Helper: Logic to check if a door is passable
% Case 1: Door is not locked (it's a regular door)
can_pass(A, B, _) :-
    \+ locked_door(A, B, _),
    \+ locked_door(B, A, _).
% Case 2: Door is locked, but we have the key
can_pass(A, B, Keys) :-
    (locked_door(A, B, Color); locked_door(B, A, Color)),
    member(Color, Keys).

% Helper: Collect keys at the current node and sort them for canonical state comparison
collect_keys(Node, CurrentKeys, NewKeys) :-
    findall(K, key(Node, K), FoundKeys),
    append(CurrentKeys, FoundKeys, AllKeys),
    sort(AllKeys, NewKeys).

% Helper: Add new states to the visited list
update_visited([], V, V).
update_visited([(Node, Keys, _)|Rest], V, [(Node, Keys)|VNew]) :-
    update_visited(Rest, V, VNew).
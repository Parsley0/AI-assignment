% ============================================================
%  FAMILY KNOWLEDGE BASE — Predicate Logic Assignment
%  3-Generation Family Tree: The Njoroge–Wanjiku Clan
%  Author : [Your Name]
%  Course : Discrete Structures / Predicate Logic
% ============================================================

% ============================================================
%  SECTION 1: FACTS — Base Clauses (Ground Truths)
% ============================================================

% --- Gender ---
male(james).
male(peter).
male(samuel).
male(david).
male(kevin).
male(collins).

female(grace).
female(mary).
female(wanjiru).
female(amina).
female(aisha).

% --- Parent facts ---
% Generation 1 → Generation 2
parent(james,   samuel).
parent(grace,   samuel).
parent(james,   wanjiru).
parent(grace,   wanjiru).

parent(peter,   david).
parent(mary,    david).
parent(peter,   amina).
parent(mary,    amina).

% Generation 2 → Generation 3
parent(samuel,  kevin).
parent(wanjiru, aisha).
parent(david,   aisha).
parent(wanjiru, collins).
parent(david,   collins).

% --- Marital facts ---
married(james,   grace).
married(peter,   mary).
married(wanjiru, david).


% ============================================================
%  SECTION 2: SIMPLE RULES
% ============================================================

% father(X, Y) — X is the father of Y
father(X, Y) :-
    male(X),
    parent(X, Y).

% mother(X, Y) — X is the mother of Y
mother(X, Y) :-
    female(X),
    parent(X, Y).

% child(X, Y) — X is a child of Y
child(X, Y) :-
    parent(Y, X).

% son(X, Y) — X is the son of Y
son(X, Y) :-
    male(X),
    child(X, Y).

% daughter(X, Y) — X is the daughter of Y
daughter(X, Y) :-
    female(X),
    child(X, Y).

% spouse(X, Y) — X and Y are married (bidirectional)
spouse(X, Y) :- married(X, Y).
spouse(X, Y) :- married(Y, X).

% sibling(X, Y) — X and Y share at least one parent
sibling(X, Y) :-
    parent(P, X),
    parent(P, Y),
    X \= Y.


% ============================================================
%  SECTION 3: INTERMEDIATE RULES
% ============================================================

% grandparent(X, Y) — X is the grandparent of Y
grandparent(X, Y) :-
    parent(X, Z),
    parent(Z, Y).

% grandchild(X, Y) — X is the grandchild of Y
grandchild(X, Y) :-
    grandparent(Y, X).

% grandfather(X, Y)
grandfather(X, Y) :-
    male(X),
    grandparent(X, Y).

% grandmother(X, Y)
grandmother(X, Y) :-
    female(X),
    grandparent(X, Y).

% uncle(X, Y) — X is the uncle of Y
uncle(X, Y) :-
    male(X),
    sibling(X, P),
    parent(P, Y).

% aunt(X, Y) — X is the aunt of Y
aunt(X, Y) :-
    female(X),
    sibling(X, P),
    parent(P, Y).

% nephew(X, Y) — X is the nephew of Y
nephew(X, Y) :-
    male(X),
    sibling(Y, P),
    parent(P, X).

% niece(X, Y) — X is the niece of Y
niece(X, Y) :-
    female(X),
    sibling(Y, P),
    parent(P, X).

% brother(X, Y) — X is the brother of Y
brother(X, Y) :-
    male(X),
    sibling(X, Y).

% sister(X, Y) — X is the sister of Y
sister(X, Y) :-
    female(X),
    sibling(X, Y).


% ============================================================
%  SECTION 4: COMPLEX RULES
% ============================================================

% cousin(X, Y) — X and Y are cousins
%   Their parents are siblings, but X ≠ Y and their parents differ.
cousin(X, Y) :-
    parent(PX, X),
    parent(PY, Y),
    sibling(PX, PY),
    X \= Y.

% ancestor(X, Y) — X is an ancestor of Y  [RECURSIVE]
%   Base case: X is a direct parent of Y.
%   Recursive case: X is a parent of some Z who is an ancestor of Y.
ancestor(X, Y) :-
    parent(X, Y).
ancestor(X, Y) :-
    parent(X, Z),
    ancestor(Z, Y).

% descendant(X, Y) — X is a descendant of Y  [uses ancestor]
descendant(X, Y) :-
    ancestor(Y, X).

% related(X, Y) — X and Y share any common ancestor
related(X, Y) :-
    ancestor(Z, X),
    ancestor(Z, Y),
    X \= Y.

% in_law(X, Y) — X is a parent-in-law of Y
%   Y's spouse's parent is X
in_law(X, Y) :-
    spouse(Y, S),
    parent(X, S).

% stepparent(X, Y) — X is a stepparent of Y
%   X is married to a parent of Y but is not Y's own parent
stepparent(X, Y) :-
    spouse(X, P),
    parent(P, Y),
    \+ parent(X, Y).


% ============================================================
%  SECTION 5: UTILITY / META RULES
% ============================================================

% is_male(X)   — guard for male membership
is_male(X)   :- male(X).

% is_female(X) — guard for female membership
is_female(X) :- female(X).

% generation_gap(X, Y, N) — how many generations between ancestor X and Y
generation_gap(X, Y, 1) :-
    parent(X, Y).
generation_gap(X, Y, N) :-
    parent(X, Z),
    generation_gap(Z, Y, N1),
    N is N1 + 1.


% ============================================================
%  SECTION 6: DYNAMIC QUERY EXAMPLES
%  Run these in a Prolog interpreter (SWI-Prolog, GNU Prolog)
% ============================================================

/*

--- SIMPLE QUERIES ---

?- father(james, X).
   X = samuel ; X = wanjiru.

?- mother(X, aisha).
   X = wanjiru.

?- sibling(wanjiru, X).
   X = samuel.

?- spouse(X, wanjiru).
   X = david.

?- daughter(X, peter).
   X = amina.

--- INTERMEDIATE QUERIES ---

?- grandparent(X, collins).
   X = james ; X = grace ; X = peter ; X = mary.

?- uncle(X, kevin).
   % (no uncles — samuel has no male siblings)
   false.

?- aunt(X, kevin).
   % wanjiru is kevin's aunt (sister of samuel)
   X = wanjiru.

?- nephew(X, samuel).
   X = kevin.   % kevin is male child of wanjiru, samuel's sibling

--- COMPLEX QUERIES ---

?- cousin(X, Y).
   X = kevin,  Y = aisha   ;
   X = kevin,  Y = collins ;
   X = aisha,  Y = kevin   ;
   X = collins, Y = kevin  ;
   ...

?- ancestor(grace, X).
   X = samuel ; X = wanjiru ; X = kevin ; X = aisha ; X = collins.

?- generation_gap(james, aisha, N).
   N = 2.

?- generation_gap(james, collins, N).
   N = 2.

?- related(kevin, aisha).
   true.

?- in_law(james, david).
   true.   % james is david's father-in-law (father of wanjiru who married david)

*/

% ============================================================
%  END OF KNOWLEDGE BASE
% ============================================================

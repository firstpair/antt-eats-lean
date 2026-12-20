# AnTT Eats Lean

*What changes when you write the same proof by hand in two proof assistants?*

By [Alexy Khrabrov](https://chiefscientist.org/)

![AnTT Eats Lean. A golden loop turns a beam of light into a fan of colors.](../../../cover/antt-eats-lean-headboard.png)

The worst printer in our new book is a brass paperweight.

A bicycle courier leaves a café with a bag of rolls and a strip of directions. At the pier she needs a return route. Put the strip under the paperweight. Lift it. Hand her the same strip.

The printer comes with a theorem. Feed the return directions back into it, and you get exactly what you started with. Both Lean and AnTT accept the proof.

The courier ends up in the park.

I wrote [*AnTT Eats Lean*](https://firstpair.org/books/antt-eats-lean/) because I wanted to know what I would actually type if I sat down to write proofs in AnTT after working in Lean. The paperweight turned out to be a good way to keep the comparison honest. Even a perfect translation of our first theorem would leave the rider stranded.

## The line I kept forgetting

Start with two directions. East turns into west, west into east. Prove that turning around twice restores the original direction.

Here is the Lean proof from the book.

```lean
theorem twice (d : Turn) : back (back d) = d := by
  cases d <;> rfl
```

And here is the AnTT proof.

```text
twice : (d : Turn) → back (back d) ≡ d
unfolding back
twice east = refl
twice west = refl
```

My favorite line is the second one. Try deleting it. The definition of `back` is right there, a few lines up. When we ran this experiment, AnTT tried opening the definition, found that the proof worked, told us which line to add and left the proof rejected.

That seemed a little officious for two directions. Then we started proving things about whole routes. At that scale I liked being able to see which proofs had looked inside the printer.

Suppose two instructions are equal. Turning each of them around will give equal answers. You can establish that without inspecting a single gear. In Lean you can apply `congrArg back` to the equality. In AnTT you can apply `ap back` to the path. The book also writes out the latter construction by hand. Given a path `p`, the expression `λ i. back (p i)` applies the same operation all along it. Read off the two ends and you have the claim.

That was the moment I wanted a book instead of a translation table.

## Put the bicycle into the theorem

Our town has three stops on a circle. Going east from the café takes you to the pier. Go east again and you reach the park. One instruction is enough to expose the paperweight.

To say what the courier needs, we introduce a function called `walk`. It takes a strip of directions and a starting place. It returns the place where the rider ends up. Now we can ask AnTT for this proof.

```text
safe : (r : Route) (x : Place) → walk (home r) (walk r x) ≡ x
```

Read it from the inside. Ride the delivery route from `x`. Starting wherever that ride ends, follow the return strip. You should get back to `x`.

The most interesting word in the Lean proof is `generalizing`. After the first instruction the bicycle is somewhere else. The argument about the rest of the ride must work from that new place. Lean lets us say `induction r generalizing x`. In the AnTT proof you can see the rider move in the recursive call itself, `safe r (step d x)`.

The two lines explain each other. If you have ever wondered which variable to generalize in an induction proof, try writing down the recursive call you wish you could make.

## The photographer objects

Getting the bicycle back is enough for the dispatcher. A photographer wants to pass the same windows in reverse order. On our circular path, those requirements differ.

Take an east step followed by a west step. Starting at the café you visit the pier and return. Flip both directions without reversing their order. You go west first, see the park and return to the café. The bicycle is back. The photographer missed the pier.

I like this example because a reader can find the next missing theorem with a cup, a saucer and a sugar bowl. Dudley does exactly that in the café on West 72nd Street.

## Read it with both files open

The [original edition](https://firstpair.org/read/antt-eats-lean/) and the [Dudley Edition](https://firstpair.org/read/antt-eats-lean/dudley/) share twelve chapters and the same checked examples. Dudley takes the other chair for twenty-two conversations. You can also download the [PDF](https://firstpair.org/antt-eats-lean/pdf/) or the [EPUB](https://firstpair.org/antt-eats-lean/epub/).

The [Lean file](https://github.com/firstpair/antt-eats-lean/blob/main/examples/Courier.lean) and [AnTT file](https://github.com/firstpair/antt-eats-lean/blob/main/examples/src/Lib.antt) are short enough to read side by side. The [check records](https://github.com/firstpair/antt-eats-lean/tree/main/checks) include the four deliberately broken drafts. Lean accepted the development. AnTT checked 37 declarations without holes. Both AnTT kernels replayed 456 items including dependencies, with the native natural-number extension enabled.

This is a companion to [*Rattle Eats Rust*](https://firstpair.org/books/rattle-eats-rust/). Thanks to the [Rattle and AnTT authors](https://github.com/anthropics/rattle), the Lean community and David Thrane Christiansen, whose [*Functional Programming in Lean*](https://lean-lang.org/functional_programming_in_lean/) gave our earlier Lean book its starting point. Codex Astra 6.3 helped me write and check both editions.

If you try just one exercise, draw the route that the photographer bought. Decide what your function should return before you write a line of proof.

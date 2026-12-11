# SPDX-License-Identifier: GPL-2.0-or-later
# LocalesForCAP: Locales, frames, coframes, meet semi-lattices of locally closed subsets, and Boolean algebras of constructible sets
#
# Implementations
#

##
AddDerivationToCAP( AreIsomorphicForObjectsIfIsHomSetInhabited,
        "AreIsomorphicForObjectsIfIsHomSetInhabited using IsEqualForObjectsIfIsHomSetInhabited",
        [ [ IsEqualForObjectsIfIsHomSetInhabited, 1 ] ],
        
  function( cat, A, B )
    
    return IsEqualForObjectsIfIsHomSetInhabited( cat, A, B );
    
end : CategoryFilter := IsPosetCategory );

##
AddDerivationToCAP( IsEqualForObjectsIfIsHomSetInhabited,
        "IsEqualForObjectsIfIsHomSetInhabited using AreIsomorphicForObjectsIfIsHomSetInhabited",
        [ [ AreIsomorphicForObjectsIfIsHomSetInhabited, 1 ] ],
        
  function( cat, A, B )
    
    return AreIsomorphicForObjectsIfIsHomSetInhabited( cat, A, B );
    
end : CategoryFilter := IsPosetCategory );

##
AddDerivationToCAP( IsEqualForObjects,
        "",
        [ [ IsHomSetInhabited, 1 ],
          [ AreIsomorphicForObjectsIfIsHomSetInhabited, 1 ] ],
        
  function( cat, A, B )
    
    return IsHomSetInhabited( cat, A, B ) and
           AreIsomorphicForObjectsIfIsHomSetInhabited( cat, A, B );
    
end : CategoryFilter := IsPosetCategory );

##
AddDerivationToCAP( DirectProduct,
        "",
        [ [ IsHomSetInhabited, 2 ] ],
        
  function( cat, L )
    
    return First( SortedList( L, { A, B } -> IsHomSetInhabited( cat, A, B ) ) );
    
end : CategoryFilter := cat -> HasIsTotalOrderCategory( cat ) and IsTotalOrderCategory( cat ) and not ( IsBound( cat!.supports_empty_limits ) and cat!.supports_empty_limits = true ) );

##
AddDerivationToCAP( Coproduct,
        "",
        [ [ IsHomSetInhabited, 2 ] ],
        
  function( cat, L )
    
    return Last( SortedList( L, { A, B } -> IsHomSetInhabited( cat, A, B ) ) );
    
end : CategoryFilter := cat -> HasIsTotalOrderCategory( cat ) and IsTotalOrderCategory( cat ) and not ( IsBound( cat!.supports_empty_limits ) and cat!.supports_empty_limits = true ) );

##
AddDerivationToCAP( SetOfGeneratingMorphismsOfCategory,
        "SetOfGeneratingMorphismsOfCategory using SetOfObjectsOfCategory, IsHomSetInhabited, and UniqueMorphism",
        [ [ SetOfObjectsOfCategory, 1 ],
          [ IsHomSetInhabited, 20 ],
          [ UniqueMorphism, 4 ] ],
        
  function( cat )
    local objects, l;
    
    objects := SetOfObjectsOfCategory( cat );
    l := Length( objects );
    
    # Compute the Hasse diagram: s → t is a covering relation iff s ≠ t,
    # Hom(s,t) is inhabited, and there is no u with s ≠ u ≠ t and
    # Hom(s,u), Hom(u,t) inhabited.  Transitivity of the order guarantees
    # that every redundant edge has such a length-2 witness, so checking
    # length-2 paths suffices (no deeper search needed).
    return Concatenation( List( [ 1 .. l ], s ->
                   List( Filtered( [ 1 .. l ], t ->
                           t <> s and
                           IsHomSetInhabited( cat, objects[s], objects[t] ) and
                           not ForAny( [ 1 .. l ], u ->
                                   u <> s and u <> t and
                                   IsHomSetInhabited( cat, objects[s], objects[u] ) and
                                   IsHomSetInhabited( cat, objects[u], objects[t] ) ) ),
                         t -> UniqueMorphism( cat, objects[s], objects[t] ) ) ) );
    
end : CategoryFilter := cat -> HasIsPosetCategory( cat ) and IsPosetCategory( cat ) and HasIsFiniteCategory( cat ) and IsFiniteCategory( cat ) );

##
AddDerivationToCAP( DecompositionOfMorphismInFinitelyGeneratedCategory,
        "DecompositionOfMorphismInFinitelyGeneratedCategory using SetOfGeneratingMorphismsOfCategory, IsEqualForObjects, and IsHomSetInhabited",
        [ [ SetOfGeneratingMorphismsOfCategory, 1 ],
          [ IsEqualForObjects, 10 ],
          [ IsHomSetInhabited, 4 ] ],
        
  function( cat, mor )
    local gmors, target, predicate, func, initial;
    
    gmors := SetOfGeneratingMorphismsOfCategory( cat );
    
    target := Target( mor );
    
    ## Parallel morphisms in a poset are equal, so any chain of generating morphisms
    ## from the source to the target of `mor` represents `mor`.
    ## Such a chain is computed as a fixpoint on pairs consisting of
    ## a word in the generating morphisms starting at the source of `mor` and the object at which this word ends.
    
    ## the fixpoint is reached once the word is not extended anymore
    predicate := { pair, pair_new } -> Length( pair[1] ) = Length( pair_new[1] );
    
    func :=
      function( pair )
        local word, current, pos;
        
        word := pair[1];
        current := pair[2];
        
        if IsEqualForObjects( cat, current, target ) then
            
            return pair;
            
        else
            
            ## `current` is strictly smaller than `target`, so the morphism from `current` to `target`
            ## is a nonempty composite of generating morphisms. Hence there is a generating morphism
            ## which starts in `current`, properly increases `current`, and ends below `target`.
            ## If there is none, then the generating morphisms do not generate the morphism `mor`.
            pos := SafePositionProperty( gmors, g ->
                           IsEqualForObjects( cat, Source( g ), current ) and
                           not IsEqualForObjects( cat, Target( g ), current ) and
                           IsHomSetInhabited( cat, Target( g ), target ) );
            
            return Pair( Concatenation( word, [ -1 + pos ] ), Target( gmors[pos] ) );
            
        fi;
        
    end;
    
    ## the empty word ends at the source of `mor`
    initial := Pair( CapJitTypedExpression( [ ], { } -> CapJitDataTypeOfListOf( IsInt ) ), Source( mor ) );
    
    ## each step properly increases the object at which the word ends, so the fixpoint is reached since the poset is finite
    return CapFixpoint( predicate, func, initial )[1];
    
end : CategoryFilter := cat -> HasIsPosetCategory( cat ) and IsPosetCategory( cat ) and HasIsFiniteCategory( cat ) and IsFiniteCategory( cat ) );

if IsPackageMarkedForLoading( "Digraphs", ">= 1.3.1" ) then

##
AddDerivationToCAP( SetOfGeneratingMorphismsOfCategory,
        "SetOfGeneratingMorphismsOfCategory using DigraphReflexiveTransitiveReduction",
        [ [ SetOfObjectsOfCategory, 1 ],
          [ IsHomSetInhabited, 2 ],
          [ UniqueMorphism, 4 ] ],
        
  function( cat )
    local objects, l, digraph;
    
    objects := SetOfObjectsOfCategory( cat );
    
    l := Length( objects );
    
    digraph := DigraphReflexiveTransitiveReduction( Digraph( objects, { obj1, obj2 } -> IsHomSetInhabited( cat, obj1, obj2 ) ) );
    
    return Concatenation( List( [ 1 .. l ], s ->
                   List( OutNeighborsOfVertex( digraph, s ), t ->
                         UniqueMorphism( cat, objects[s], objects[t] ) ) ) );
    
end : CategoryFilter := cat -> HasIsPosetCategory( cat ) and IsPosetCategory( cat ) and HasIsFiniteCategory( cat ) and IsFiniteCategory( cat ) );

##
AddDerivationToCAP( DecompositionOfMorphismInFinitelyGeneratedCategory,
        "SetOfGeneratingMorphismsOfCategory using DigraphShortestPath",
        [ [ SetOfObjectsOfCategory, 1 ],
          [ IsHomSetInhabited, 2 ],
          [ IsEqualForObjects, 5 ],
          [ UniqueMorphism, 2 ],
          [ IsEqualForMorphismsOnMor, 4 ],
          [ IsCongruentForMorphisms, 4 ] ],
        
  function( cat, mor )
    local objects, l, digraph, source, target, s, t, path, func;
    
    objects := SetOfObjectsOfCategory( cat );
    
    l := Length( objects );
    
    digraph := DigraphReflexiveTransitiveReduction( Digraph( objects, { obj1, obj2 } -> IsHomSetInhabited( cat, obj1, obj2 ) ) );
    
    source := Source( mor );
    target := Target( mor );
    
    if IsEqualForObjects( cat, source, target ) then
        
        return CapJitTypedExpression( [ ], { } -> CapJitDataTypeOfListOf( IsInt ) );
        
    else
        
        s := SafeUniquePositionProperty( objects, obj -> IsEqualForObjects( cat, source, obj ) );
        t := SafeUniquePositionProperty( objects, obj -> IsEqualForObjects( cat, target, obj ) );
        
        path := DigraphShortestPath( digraph, s, t )[1];
        
        func :=
          function( i )
            local mor;
            
            mor := UniqueMorphism( cat, objects[path[i]], objects[path[i + 1]] );
            
            return -1 + SafeUniquePositionProperty( SetOfGeneratingMorphisms( cat ), gen ->
                   IsEqualForMorphismsOnMor( cat, mor, gen ) and IsCongruentForMorphisms( cat, mor, gen ) );
            
        end;
        
        return List( [ 1 .. Length( path ) - 1 ], func );
        
    fi;
    
end : CategoryFilter := cat -> HasIsPosetCategory( cat ) and IsPosetCategory( cat ) and HasIsFiniteCategory( cat ) and IsFiniteCategory( cat ) );

fi;

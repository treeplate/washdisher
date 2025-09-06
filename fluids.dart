//Copied from https://repl.it/@treeplate/AllAboutFluids#fluids.dart

//Air
//NamedFluid
//Spreadable
//Solid
//SolubleSolid
//Toast
//Butter
//Water
//Coffee
//Sugar
//SeparatedFluids

abstract class Fluid {
  const Fluid();
  String get description;
  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if(other == this)
      return this;
    if (!tryReversed)
      return SeparatedFluids(<Fluid>{this, other});
    return other.mixWith(this, tryReversed: false);
  }
}

class Air extends Fluid {
  const Air();
  String get description => 'just air';
  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    return other;
  }
}

class NamedFluid extends Fluid {
  const NamedFluid(this.name);
  operator ==(Fluid fluid){
    if(fluid is NamedFluid)
      return (fluid as NamedFluid).name == name;
    return false;
  }
  final String name;
  String get description => "$name";
}

class Spreadable extends NamedFluid {
  const Spreadable(String name) : super(name);
}

class Solid extends NamedFluid {
  const Solid(String name) : super(name);
}

class SolubleSolid extends Solid {
  const SolubleSolid(String name) : super(name);
}

class Water extends Fluid {
  const Water({this.dissolvedSolubleSolids = const <Fluid>{}});

  final Set<Fluid> dissolvedSolubleSolids;

  String get description {
    if (dissolvedSolubleSolids.isEmpty)
      return 'water';
    return 'water with dissolved ${dissolvedSolubleSolids.map((Fluid fluid) => fluid.description).join(', ')}';
  }

  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is SolubleSolid)
      return Water(dissolvedSolubleSolids: dissolvedSolubleSolids.toSet()..add(other));
    if (other is Water)
      return Water(dissolvedSolubleSolids: dissolvedSolubleSolids.union(other.dissolvedSolubleSolids));
    return super.mixWith(other, tryReversed: tryReversed);
  }
}

class LemonJuice extends NamedFluid{
  const LemonJuice() : super('lemon juice');
  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is Water && other.dissolvedSolubleSolids.any((Fluid other) => other is Sugar))
      return Lemonade();
    return super.mixWith(other, tryReversed: tryReversed);
  }
}

class Lemonade extends NamedFluid{
  const Lemonade() : super('lemonade');
  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is Water || other is Sugar || other is LemonJuice) {
       return Lemonade();
    }      
    return super.mixWith(other, tryReversed: tryReversed);
  }
}

class Coffee extends Fluid {
  const Coffee({ this.isSweet = false});

  final bool isSweet;

  String get description {
    return '${isSweet ? "sweet " : ""}coffee';
  }

  operator ==(Fluid fluid){
      return fluid is Coffee && fluid.isSweet == isSweet;
  }

  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is Sugar)
      return Coffee(isSweet: true);
    if (other is Water) {
      Set<Fluid> newSolubleSolids = other.dissolvedSolubleSolids.toSet();
      final bool newIsSweet = isSweet || newSolubleSolids.any((Fluid other) => other is Sugar);
      if (newIsSweet)
        newSolubleSolids.removeWhere((Fluid solubleSolid) => solubleSolid is Sugar);
      if (newSolubleSolids.isEmpty)
        return Coffee(isSweet: newIsSweet);
      return Coffee(isSweet: newIsSweet).mixWith(Water(dissolvedSolubleSolids: newSolubleSolids));
    }
    return super.mixWith(other, tryReversed: tryReversed);
  }
}

class Sugar extends SolubleSolid {
  const Sugar() : super('sugar');
}

/*class TeaLeaves extends NamedFluid {
  const TeaLeaves() : super('tea leaves');
  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is Water)
      return const Tea();
    return super.mixWith(other, tryReversed: tryReversed);
  }
}*/

class SeparatedFluids extends Fluid {
  SeparatedFluids(this.fluids);
  final Set<Fluid> fluids;

  Fluid join(){
    List things = fluids.toList();
    if(things.length > 1){
      for(int x = 0; x < things.length-1; x++){
        for(int y = x + 1; y < things.length; y++){
          if(things[x].mixWith(things[y]) is! SeparatedFluids){
            Fluid mixed = things[x].mixWith(things[y]);
            List newList = things.toList()..remove(things[x]);
            newList.remove(things[y]);
            newList.add(mixed);
            return SeparatedFluids(newList.toSet()).join();
          }
        }
      }
      return this;
    }
    return things.single;
  }

  String get description => 'mixture of ${fluids.map((Fluid fluid) => fluid.description).join(', ')}';

  Fluid mixWith(Fluid other, { bool tryReversed = true }) {
    if (other is SeparatedFluids){
      return SeparatedFluids(fluids.union(other.fluids)).join();
    }
    return SeparatedFluids(fluids.toSet()..add(other)).join();
  }
}
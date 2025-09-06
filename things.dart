import 'fluids.dart';

class Maker {
  Maker._(this._caller);
  final Thing Function() _caller;
}

class Manager {
  Manager(List<Maker> makers): _things = makers.map((Maker maker) => maker._caller()).toList();
  final List<Thing> _things;
  T getItem<T extends Thing>() {
    return _things.singleWhere((Thing thing) => thing is T);
  }
  List<T> getAll<T extends Thing>() => _things.whereType<T>().toList();
}

class Dishwasher extends Thing {
  Dishwasher._(): super._();
  static Maker maker = Maker._(() => Dishwasher._());
  void takeAll(List<Dishwashable> iDishwashables)=> _dishwashables.addAll(iDishwashables);
  List<Dishwashable> _dishwashables = [];
  void run() => _dishwashables.forEach((Dishwashable dishwashable) => dishwashable._clean());
  String toString() => "Dishwasher with $_dishwashables";
}

class Plate extends Dishwashable {
  Plate._(): super._();
  static Maker maker = Maker._(() => Plate._());
}

abstract class Dishwashable extends Thing {
  Dishwashable._(): super._();
  bool _dirty = true;
  void _clean() {
    _dirty = false;
  }
  String toString() => "$runtimeType: ${_dirty ? "Dirty" : "Clean"}";
}

class Thing {
  Thing._();
}

class SugarBowl extends Cup {
  SugarBowl._(String name) : super._(name, contents: sugar);
  
  static Maker maker(String name) => Maker._(() => SugarBowl._(name));
  static const Fluid sugar = const Sugar();

  void tea() {
    onError("\u001b[31mERR: cup #$name says he's a sugarbowl while trying to make tea.");
  }

  void fill() {
    pourIn(sugar);
  }
}

class CoffeePot extends Cup {
  CoffeePot._(String name) : super._(name);

  static Maker maker(String name) => Maker._(() => CoffeePot._(name));

  static const Fluid coffeeLiquid = const Coffee();

  void coffee() {
    if (_contents is Air) {
      _contents = coffeeLiquid;
      print("\u001b[0mMade coffee in pot #$name");
    } else {
      onError("\u001b[31mERR: Tried to make coffee in coffee pot #$name holding ${_contents.description}.");
    }
  }
}

class Sink extends Thing{
  Sink._():super._();
  static Maker maker = Maker._(() => Sink._());
  void fill(Cup cup){
    cup.pourIn(Water());
    print("Filled ${cup.description} with water");
  }
}

class Teapot extends Cup {
  Teapot._(String name) : super._(name);
  
  static Maker maker(String name) => Maker._(() => Teapot._(name));

  static Fluid teaLiquid = const NamedFluid('tea');

  void tea() {
    if (_contents is Air) {
      _contents = teaLiquid;
      print("\u001b[0mCup #$name: I've tipped over and poured out.");
    } else {
      onError("\u001b[31mERR: Tried to make tea in teapot #$name holding ${_contents.description}.");
    }
  }
  void coffee() {
    onError("\u001b[31mERR 418: Tried to make coffee in cup #$name, but it is a teapot.");
  }
}

class Cup extends Dishwashable {
  //from https://repl.it/@treeplate/AllAboutFluids#utilities.dart
  Cup._(this.name, {Fluid contents = air }): super._() {
    _contents = contents;
  }

  static Maker maker(String name, {Fluid contents = air}) => Maker._(() => Cup._(name, contents: contents));
  Function whenDirty = (Cup cup){};
  Function onError = (String cup){};
  final String name;
  Fluid _contents;

  static const Fluid air = const Air();

  bool pourIn(Fluid liquid) {
    if(!_dirty){
      _contents = _contents.mixWith(liquid);
      print("\u001b[0mPoured ${liquid.description} into cup #$name, now contains ${_contents.description}.");
      return true;
    } else {
      onError("\u001b[31mERR: Cup #$name is dirty and so cannot take stuff");
      return false;
    }
  }
  
  void pourInto(Cup into) {
    if (_contents is! Air && into.pourIn(_contents)) {
      print("\u001b[0mPoured ${_contents.description} from cup #$name to cup #${into.name}.");
      _contents = air;
      _dirty = true;
      whenDirty(this);
    } else {
      onError("\u001b[31mERR: Tried to pour empty cup #$name into cup #${into.name}, or cup #${into.name} is dirty.");
    }
  }

  void tea(){
    onError("\u001b[31mERR: This kind of cup can't brew tea");
  }

  void coffee(){
    onError("\u001b[31mERR: This kind of cup can't brew coffee");
  }

  void fill(){
    onError("\u001b[31mERR: Not a sugarbowl");
  }

  String get description {
    if (_contents is! Air)
      return '\u001b[0m$runtimeType #$name contains ${_contents.description}.';
    return '\u001b[0m$runtimeType #$name is empty and ${_dirty ? "dirty" : "clean"}.';
  }
}

class Lemon extends Thing {
  Lemon._(): super._();
  static Maker maker = Maker._(() => Lemon._());
  void squeezeInto(Cup cup){
    cup.pourIn(LemonJuice());
  }
}
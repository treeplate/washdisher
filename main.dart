import 'things.dart';
void main() {
	Manager manager = Manager([Dishwasher.maker, Plate.maker, Plate.maker, Plate.maker, Teapot.maker("TPot")]);
  Dishwasher dishwasher = manager.getItem<Dishwasher>();
  List<Plate> plates = manager.getAll<Plate>();
  print(plates.cast<Thing>() + [dishwasher]);
  dishwasher.takeAll(plates);
  dishwasher.run();
  print(dishwasher);
}
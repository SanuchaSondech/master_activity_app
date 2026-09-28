import '../../../../core/models/focus_canvas_element_model.dart';

abstract interface class FocusRepository {
  Future<List<FocusCanvasElement>> getFocusElements(DateTime date);
  Future<void> saveFocusElements(DateTime date, List<FocusCanvasElement> elements);
  Future<void> deleteFocusElement(String elementId);
}

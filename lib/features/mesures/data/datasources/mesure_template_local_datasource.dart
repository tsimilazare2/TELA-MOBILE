import 'package:hive/hive.dart';

import '../../domain/entities/mesure_template.dart';

abstract class MesureTemplateLocalDataSource {
  Future<void> addTemplate(MesureTemplate template);
  Future<void> updateTemplate(MesureTemplate template);
  Future<void> deleteTemplate(String id);
  Future<List<MesureTemplate>> getCachedTemplates();
}

class MesureTemplateLocalDataSourceImpl implements MesureTemplateLocalDataSource {
  static const boxName = 'mesure_templates_box';

  @override
  Future<void> addTemplate(MesureTemplate template) async {
    final box = await Hive.openBox<Map>(boxName);
    await box.put(template.id, template.toJson());
  }

  @override
  Future<void> deleteTemplate(String id) async {
    final box = await Hive.openBox<Map>(boxName);
    await box.delete(id);
  }

  @override
  Future<List<MesureTemplate>> getCachedTemplates() async {
    final box = await Hive.openBox<Map>(boxName);
    return box.values
        .cast<Map>()
        .map((json) => MesureTemplate.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }

  @override
  Future<void> updateTemplate(MesureTemplate template) async {
    final box = await Hive.openBox<Map>(boxName);
    await box.put(template.id, template.toJson());
  }
}

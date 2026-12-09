import 'package:flutter_food_tracker_app/models/eat.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class SupabaseService {
  //ก่อนจะทำงานใดๆ ให้สร้าง instance(object,ตัวแทน) ของsupabase เพื่อเรียกใช้ทำงานใดๆ
  final supabase = Supabase.instance.client;

  //1. method อัพโหลดรูปไปยัง Bucket ของ Supabase
 //ใช้file ไม่สามารถใข้ได้กับ web ต้องใช้Uint8List แทน
 //เลยไปใช้xfileแทน
  Future<String> uploadImageToSupabase(XFile imageFile) async {
   
    //ก่อนอัพโหลดให้สร้างชื่อไฟล์ใหม่เพื่อกันไม่ให้ชื่อไฟล์ซ้ำกัน เลยเอาวันที่มารวมด้วย
    //แล้วเก็บไว้ในตัวแปรในที่นี้ใช้ชื่อว่า newFileName
    final newFileName = "${DateTime.now().millisecondsSinceEpoch}_${imageFile.name}";
  
    //อัพโหลดไฟท์ที่ได้ไปยัง supabase uploadเป็นไบนารี่ไฟลื
    await supabase.storage.from('eat_bk').uploadBinary(
      newFileName,
      await imageFile.readAsBytes(),//อ่านไฟล์เป็นไบนารี่
      fileOptions: FileOptions(contentType: 'image/jpeg'),
    );
    
    //เอาที่อยู่ของไฟล์ที่อัปโหลดส่งกลับมา จากbucket eat_bk
    return supabase.storage.from('eat_bk').getPublicUrl(newFileName);
  }

  //2. method เพิ่มข้อมูลไปยัง Table

  Future<void> insertEatDate(Eat eat)//eat คือ object ของ class eat ที่เราสร้างไว้ในไฟล์ eat.dart และ eat มี method toJson() เพื่อแปลง object เป็น json
   async {
    //สั่งให้insertที่ eat_tracker(ชื่อตาราง)
    await supabase.from('eat_tracker').insert(eat.toJson());//ที่toJson() คือการแปลงobject eat เป็นjsonเพื่อส่งไปยังsupabase
  }

  //3. method ดึงข้อมูลทั้งหมดจาก Table
  Future<List<Eat>> getAlleatData() async {
    final response = await supabase.from('eat_tracker').select('*');
    //แปลงข้อมูลที่ได้จากsupabaseเป็นList<eat>
    return (response as List).map((e) => Eat.fromJson(e)).toList();
  }

  //4. medthod แก้ไขข้อมูลใน Table
  Future<void> updateeatData(Eat eat, String id) async {
    await supabase.from('eat_tracker').update(eat.toJson()).eq('id', id);
  }

  //5. method ลบข้อมูลออกจาก Bucket ของ Supabase
  Future<void> deleteImageFromBucket(String fileName) async {
    await supabase.storage.from('eat_bk').remove([fileName]);
  }

  //6. method ลบข้อมูลออกจาก Table
  Future<void> deleteeatData(String id) async {
    await supabase.from('eat_tracker').delete().eq('id', id);
    }
}
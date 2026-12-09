import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/eat.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  // ตัวแปรเก็บรูปภาพ
  Uint8List? imageByte;
  XFile? xFile;

  // ตัวควบคุม TextField 
  final TextEditingController eatWhatCtrl = TextEditingController();
  final TextEditingController eatPayCtrl = TextEditingController();
  final TextEditingController eatWhoCtrl = TextEditingController();
  final TextEditingController eatDateCtrl = TextEditingController();

  // ตัวแปรเก็บมื้ออาหารที่เลือก และวันที่
  final List<String> mealOptions = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  String selectedMeal = 'เช้า';
  DateTime? selectedDate;

  @override
  void dispose() {
    eatWhatCtrl.dispose();
    eatPayCtrl.dispose();
    eatWhoCtrl.dispose();
    eatDateCtrl.dispose();
    super.dispose();
  }

  // เมธอดเปิดกล้อง
  Future<void> openCameraAndTakePicture() async {
    final pickImage = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 80,
    );

    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      if (!mounted) return;
      setState(() {
        imageByte = bytes;
        xFile = pickImage;
      });
    }
  }

  // เมธอดเปิดแกลอรี่
  Future<void> openGalleryAndSelectPicture() async {
    final pickImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickImage != null) {
      final bytes = await pickImage.readAsBytes();
      if (!mounted) return;
      setState(() {
        imageByte = bytes;
        xFile = pickImage;
      });
    }
  }

  // เมธอดเปิดปฏิทินเลือกวันที่
  Future<void> selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        eatDateCtrl.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void showSnackBarMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 0, 0),
        title: const Text(
          'Food Tracker (เพิ่ม)',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ส่วนเลือกรูปภาพ
              Center(
                child: xFile == null
                    ? InkWell(
                        onTap: openCameraAndTakePicture,
                        child: Icon(
                          Icons.add_a_photo,
                          size: screenWidth * 0.25,
                          color: Colors.grey,
                        ),
                      )
                    : InkWell(
                        onTap: openGalleryAndSelectPicture,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.memory(
                            imageByte!,
                            width: screenWidth * 0.4,
                            height: screenWidth * 0.4,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
              ),
              SizedBox(height: screenHeight * 0.03),

              // 1. กินอะไร
              const Text('กินอะไร', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              TextField(
                controller: eatWhatCtrl,
                decoration: InputDecoration(
                  hintText: 'เช่น KFC , Pizza',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              // 2. กินมื้อไหน (แบบตัวเลือก ChoiceChip)
              const Text('กินมื้อไหน', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              Wrap(
                spacing: 10,
                children: mealOptions.map((meal) {
                  final isSelected = selectedMeal == meal;
                  return ChoiceChip(
                    label: Text(
                      meal,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: Colors.green,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          selectedMeal = meal;
                        });
                      }
                    },
                  );
                }).toList(),
              ),
              SizedBox(height: screenHeight * 0.02),

              // 3. กินไปเท่าไหร่
              const Text('กินไปเท่าไหร่', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              TextField(
                controller: eatPayCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'เช่น 299.50',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              // 4. กินกันกี่คน
              const Text('กินกันกี่คน', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              TextField(
                controller: eatWhoCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'เช่น 1, 2, 3, ...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              // 5. กินไปวันไหน
              const Text('กินไปวันไหน', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 6),
              TextField(
                controller: eatDateCtrl,
                readOnly: true,
                onTap: selectDate,
                decoration: InputDecoration(
                  hintText: 'เช่น 2020-01-03',
                  suffixIcon: const Icon(Icons.calendar_month),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.04),

              // ปุ่มบันทึก
              ElevatedButton(
                onPressed: () async {
                  // 1. ตรวจสอบว่ากรอกข้อมูลครบไหม
                  if (eatWhatCtrl.text.trim().isEmpty ||
                      eatPayCtrl.text.trim().isEmpty ||
                      eatWhoCtrl.text.trim().isEmpty ||
                      selectedDate == null) {
                    showSnackBarMessage('กรุณาป้อนข้อมูลให้ครบ...', Colors.red);
                    return;
                  }

                  // 2. ตรวจสอบค่าตัวเลข (eatpay)
                  int? pay = int.tryParse(eatPayCtrl.text.trim());
                  if (pay == null) {
                    showSnackBarMessage(
                        'กรุณากรอกราคาและจำนวนคนเป็นตัวเลขจำนวนเต็มเท่านั้น',
                        Colors.red);
                    return;
                  }

                  showSnackBarMessage('กำลังบันทึกข้อมูล...', Colors.blueGrey);

                  try {
                    // 3. อัปโหลดรูป (ถ้ามี)
                    String imageUrl = '';
                    if (xFile != null) {
                      imageUrl =
                          await SupabaseService().uploadImageToSupabase(xFile!);
                    }

                    // 4. แพ็กข้อมูลและบันทึกลง Table
                    Eat eat = Eat(
                      eatwhat: eatWhatCtrl.text.trim(),
                      eatwhen:
                          selectedMeal, 
                      eatpay: pay,
                      eatwho: eatWhoCtrl.text.trim(),
                      eatdate: selectedDate,
                      eatimageUrl: imageUrl,
                    );

                    await SupabaseService().insertEatDate(eat);

                    if (!context.mounted) return;
                    showSnackBarMessage('บันทึกข้อมูลเสร็จสิ้น', Colors.green);
                    Navigator.pop(context);
                  } catch (e) {
                    debugPrint('ERROR ตอนบันทึก: $e');
                    if (!context.mounted) return;
                    showSnackBarMessage('เกิดข้อผิดพลาด: $e', Colors.red);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  fixedSize: Size(screenWidth, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'บันทึก',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              SizedBox(height: screenHeight * 0.02),

              // ปุ่มยกเลิก
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    eatWhatCtrl.clear();
                    eatPayCtrl.clear();
                    eatWhoCtrl.clear();
                    eatDateCtrl.clear();
                    selectedMeal = 'เช้า';
                    selectedDate = null;
                    xFile = null;
                    imageByte = null;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  fixedSize: Size(screenWidth, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text(
                  'ยกเลิก',
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

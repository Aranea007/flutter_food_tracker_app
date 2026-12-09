import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/eat.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:image_picker/image_picker.dart';

class UpdateDeleteFoodTrackerUi extends StatefulWidget {
  // สร้างตัวแปรไว้เก็บข้อมูลจากอีกหน้าที่ส่งมาให้
  Eat? eatDateShowUD;

  // เอาตัวแปรมารับค่า
  UpdateDeleteFoodTrackerUi({super.key, this.eatDateShowUD});

  @override
  State<UpdateDeleteFoodTrackerUi> createState() =>
      _UpdateDeleteFoodTrackerUiState();
}

class _UpdateDeleteFoodTrackerUiState extends State<UpdateDeleteFoodTrackerUi> {
  // คำสั่งเปิดกล้องหรือเปิด gallery
  Uint8List? imageByte;
  XFile? xFile;

  // เมธอดเปิดกล้องเพื่อถ่ายรูป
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

  // เมธอดเปิดแกลอรี่เพื่อเลือกรูป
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

  // ตัวควบคุม TextField 
  TextEditingController eatWhatCtrl = TextEditingController();
  TextEditingController eatPayCtrl = TextEditingController();
  TextEditingController eatWhoCtrl = TextEditingController();
  TextEditingController eatDateCtrl = TextEditingController();
  DateTime? selectedDate;

  // 1. เพิ่มตัวเลือกมื้ออาหารเหมือนหน้า Add
  final List<String> mealOptions = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  String selectedMeal = 'เช้า';

  @override
  void initState() {
    super.initState();
    // เอาข้อมูลที่ส่งมากำหนดให้ตัว controller
    eatWhatCtrl.text = widget.eatDateShowUD!.eatwhat ?? '';
    eatPayCtrl.text = widget.eatDateShowUD!.eatpay?.toString() ?? '';
    eatWhoCtrl.text = widget.eatDateShowUD!.eatwho ?? '';

    // 2. ตั้งค่ามื้ออาหารเริ่มต้นตามข้อมูลเดิมที่ส่งมา
    final currentMeal = widget.eatDateShowUD!.eatwhen ?? '';
    selectedMeal = mealOptions.contains(currentMeal) ? currentMeal : 'เช้า';

    selectedDate = widget.eatDateShowUD!.eatdate ?? DateTime.now();
    eatDateCtrl.text =
        '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    eatWhatCtrl.dispose();
    eatPayCtrl.dispose();
    eatWhoCtrl.dispose();
    eatDateCtrl.dispose();
    super.dispose();
  }

  Future<void> selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 0, 0),
        title: const Text(
          'Food Tracker(แก้ไข/ลบ)',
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
          padding: const EdgeInsets.only(left: 40, right: 40, top: 50),
          child: Center(
            child: Column(
              children: [
                // ตรวจว่ามีไฟล์รูปไหม
                xFile != null
                    ? InkWell(
                        onTap: openGalleryAndSelectPicture,
                        child: Image.memory(
                          imageByte!,
                          width: MediaQuery.of(context).size.width * 0.5,
                          height: MediaQuery.of(context).size.height * 0.22,
                          fit: BoxFit.cover,
                        ),
                      )
                    : (widget.eatDateShowUD!.eatimageUrl != null &&
                            widget.eatDateShowUD!.eatimageUrl != '')
                        ? InkWell(
                            onTap: openGalleryAndSelectPicture,
                            child: Image.network(
                              widget.eatDateShowUD!.eatimageUrl!,
                              width: MediaQuery.of(context).size.width * 0.5,
                              height: MediaQuery.of(context).size.height * 0.22,
                              fit: BoxFit.cover,
                            ),
                          )
                        : InkWell(
                            onTap: openGalleryAndSelectPicture,
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: MediaQuery.of(context).size.width * 0.5,
                              height: MediaQuery.of(context).size.height * 0.22,
                              fit: BoxFit.cover,
                            ),
                          ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.02,
                ),

                // กินอะไร
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'กินอะไร',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                      color: Colors.black,
                    ),
                  ),
                ),
                TextField(
                  controller: eatWhatCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น ข้าวกะเพรา, ก๋วยเตี๋ยว หรือ อื่นๆ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.02,
                ),

                // 3. กินมื้อไหน 
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'กินมื้อไหน',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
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
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.02,
                ),

                // จ่ายไปเท่าไหร่
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'กินไปเท่าไหร่',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                      color: Colors.black,
                    ),
                  ),
                ),
                TextField(
                  controller: eatPayCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'เช่น 50, 100, 120 หรือ อื่นๆ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.02,
                ),

                // กินกับใคร
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'กินกันกี่คน',
                    style: TextStyle(
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                      color: Colors.black,
                    ),
                  ),
                ),
                TextField(
                  controller: eatWhoCtrl,
                  decoration: InputDecoration(
                    hintText: 'เช่น คนเดียว, เพื่อน, แฟน หรือ อื่นๆ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.05,
                ),
                Align(
                    alignment: Alignment.centerLeft,
                    child: Text('กินไปวันไหน', style: TextStyle(fontSize: 16))),
                SizedBox(height: 6),
                TextField(
                  controller: eatDateCtrl,
                  readOnly: true,
                  onTap: selectDate,
                  decoration: InputDecoration(
                    hintText: 'เลือกวันที่',
                    suffixIcon: const Icon(Icons.calendar_month),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.05,
                ),
                // ปุ่มบันทึกแก้ไขข้อมูล
                ElevatedButton(
                  onPressed: () async {
                    // 4. เอา eatWhenCtrl ออกจากเงื่อนไขตรวจสอบค่าว่าง
                    if (eatWhatCtrl.text.trim().isEmpty ||
                        eatPayCtrl.text.trim().isEmpty ||
                        eatWhoCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('กรุณาป้อนข้อมูลให้ครบ...'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    // ตรวจสอบว่ายอดเงินเป็นตัวเลขจำนวนเต็มหรือไม่
                    int? pay = int.tryParse(eatPayCtrl.text.trim());
                    if (pay == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              'กรุณากรอกจำนวนเงินเป็นตัวเลขจำนวนเต็มเท่านั้น'),
                          backgroundColor: Colors.red,
                          duration: Duration(seconds: 2),
                        ),
                      );
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('กำลังบันทึกข้อมูล...'),
                        duration: Duration(seconds: 1),
                      ),
                    );

                    try {
                      // อัปโหลดรูป (ถ้ามี)
                      String imageUrl = widget.eatDateShowUD!.eatimageUrl ?? '';
                      if (xFile != null) {
                        if (imageUrl.isNotEmpty) {
                          await SupabaseService().deleteImageFromBucket(
                            imageUrl.split('/').last,
                          );
                        }
                        imageUrl = await SupabaseService()
                            .uploadImageToSupabase(xFile!);
                      } else {
                        imageUrl = widget.eatDateShowUD!.eatimageUrl ?? '';
                      }

                      // ส่งค่า selectedMeal แทน eatWhenCtrl
                      Eat eat = Eat(
                        eatwhat: eatWhatCtrl.text.trim(),
                        eatwhen: selectedMeal,
                        eatpay: pay,
                        eatwho: eatWhoCtrl.text.trim(),
                        eatdate:
                            widget.eatDateShowUD!.eatdate ?? DateTime.now(),
                        eatimageUrl: imageUrl,
                      );

                      await SupabaseService()
                          .updateeatData(eat, widget.eatDateShowUD!.id!);

                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('บันทึกข้อมูลเสร็จสิ้น'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ),
                      );

                      Navigator.pop(context);
                    } catch (e) {
                      debugPrint('ERROR ตอนบันทึก: $e');
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('เกิดข้อผิดพลาด: $e'),
                          backgroundColor: Colors.red,
                          duration: const Duration(seconds: 5),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    fixedSize: Size(
                      MediaQuery.of(context).size.width,
                      55,
                    ),
                  ),
                  child: Text(
                    'บันทึกแก้ไข',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                    ),
                  ),
                ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.02,
                ),

                // ปุ่มลบข้อมูล
                ElevatedButton(
                  onPressed: () async {
                    final oldUrl = widget.eatDateShowUD!.eatimageUrl ?? '';
                    if (oldUrl.isNotEmpty) {
                      await SupabaseService().deleteImageFromBucket(
                        oldUrl.split('/').last,
                      );
                    }

                    await SupabaseService()
                        .deleteeatData(widget.eatDateShowUD!.id!);

                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('ลบข้อมูลเรียบร้อยแล้ว'),
                        backgroundColor: Colors.green,
                        duration: Duration(seconds: 2),
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    fixedSize: Size(
                      MediaQuery.of(context).size.width,
                      55,
                    ),
                  ),
                  child: Text(
                    'ลบข้อมูล',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: MediaQuery.of(context).size.width * 0.05,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

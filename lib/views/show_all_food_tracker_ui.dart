import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/eat.dart';
import 'package:flutter_food_tracker_app/services/supabase_service.dart';
import 'package:flutter_food_tracker_app/views/add_food_tracker_ui.dart';
import 'package:flutter_food_tracker_app/views/update_delete_food_tracker_ui.dart';

class ShowAllFoodTrackerUi extends StatefulWidget {
  const ShowAllFoodTrackerUi({super.key});

  @override
  State<ShowAllFoodTrackerUi> createState() => _ShowAllFoodTrackerUiState();
}

class _ShowAllFoodTrackerUiState extends State<ShowAllFoodTrackerUi> {
  //ตัวแปรไว้เก็บค่าที่ดึงมาจากsupabase
  List<Eat>? eats;

  //สร้างmethodดึงข้อมูลจากsupabase
  Future<void> fetchAllEats() async {
    //ดึงข้อมูลผ่านSupabaseService()
    final data = await SupabaseService().getAlleatData();

    //เอาข้อมูลที่ได้มาเก็บไว้ในตัวแปร
    setState(() {
      eats = data;
    });
  }

  @override
  void initState() {
    //เรียกใช้คำสั่งดึงข้อมูลจากsupabase
    fetchAllEats();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 255, 0, 0),
        title: Text(
          'Food Tracker',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      //floatingActionButton: FloatingActionButton(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddFoodTrackerUi(),
            ),
          );

          //สั่งให้ดึงข้อมูลจากsupabase มาอีกรอบ
          fetchAllEats();
        },
        child: Icon(
          Icons.add,
          color: const Color.fromARGB(255, 255, 255, 255),
        ),
        backgroundColor: const Color.fromARGB(255, 255, 0, 0),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      body: Center(
        child: Column(
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.05,
            ),
            Container(
              width: MediaQuery.of(context).size.width * 0.5,
              height: MediaQuery.of(context).size.height * 0.22,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/logo.png'),
                ),
              ),
            ),
            SizedBox(
              height: MediaQuery.of(context).size.height * 0.05,
            ),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.all(10),
                separatorBuilder: (context, index) => SizedBox(height: 0),
                itemCount: eats?.length ?? 0,
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        onTap: () async {
                          //ทุกครั้งที่กดจะไปที่หน้าจอ Update แบบย้อนกลับได้
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => UpdateDeleteFoodTrackerUi(
                                eatDateShowUD: eats![index],
                              ),
                            ),
                          );
                          //เสร็จแล้วให้ดึงข้อมูลจากsupabaseมาอีกรอบเพื่อupdateหน้าจอ
                          fetchAllEats();
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        tileColor: index % 2 == 0
                            ? Colors.green[100]
                            : Colors.grey[200],
                        title: Text(
                          'กินอะไร:${eats![index].eatwhat}',
                        ),
                        subtitle: Text(
                          'วันที่: ${eats![index].eatdate?.toIso8601String().split('T')[0] ?? ''} มื้อ: ${eats![index].eatwhen}',
                        ),
                        trailing: Icon(
                          Icons.arrow_forward_ios,
                          color: Colors.deepOrange,
                        ),
                        leading: (eats![index].eatimageUrl == null ||
                                eats![index].eatimageUrl!.isEmpty)
                            ? Image.asset(
                                'assets/images/logo.png',
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              )
                            : Image.network(
                                eats![index].eatimageUrl!,
                                width: 50,
                                height: 50,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

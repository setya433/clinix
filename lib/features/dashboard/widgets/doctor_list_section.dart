import 'package:clinix/features/dashboard/helper/shared_helper_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class DoctorList extends StatelessWidget {
  final List<QueryDocumentSnapshot> doctors;

  const DoctorList(this.doctors);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: doctors.map((doc) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF4A7AFF),
                child: Icon(Icons.person, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(
                doc['name'],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}


// class _DoctorListSectionState extends State<DoctorListSection>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     )..forward();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final doctors = ['Dr. Andi', 'Dr. Maya', 'Dr. Rudi'];

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Doctors',
//           style: TextStyle(
//             fontFamily: 'Inter',
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 12),
//         ...List.generate(doctors.length, (i) {
//           final animation = CurvedAnimation(
//             parent: _controller,
//             curve: Interval(i * 0.2, 1, curve: Curves.easeOut),
//           );

//           return FadeTransition(
//             opacity: animation,
//             child: _DoctorCard(name: doctors[i]),
//           );
//         }),
//       ],
//     );
//   }
// }

// class _DoctorCard extends StatelessWidget {
//   final String name;

//   const _DoctorCard({required this.name});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 6),
//           )
//         ],
//       ),
//       child: Row(
//         children: [
//           const CircleAvatar(
//             radius: 22,
//             backgroundColor: Color(0xFFEAF2FD),
//             child: Icon(Icons.person, color: Color(0xFF4A90E2)),
//           ),
//           const SizedBox(width: 12),
//           Text(
//             name,
//             style: const TextStyle(
//               fontFamily: 'Inter',
//               fontSize: 15,
//               fontWeight: FontWeight.w500,
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

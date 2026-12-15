import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
    width: 824,
    height: 1834,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(color: const Color(0xFFF5EDDD)),
    child: Stack(
        children: [
            Container(
                width: double.infinity,
                height: 114,
                padding: const EdgeInsets.only(top: 35, left: 52),
                child: Stack(
                    children: [
                        Text(
                            'Dashboard',
                            style: TextStyle(
                                color: const Color(0xFF181818),
                                fontSize: 42,
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w700,
                            ),
                        ),
                        Positioned(
                            left: 52,
                            top: 88,
                            child: Container(
                                width: 252,
                                height: 4,
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFF802521)),
                                        ),
                                        Container(
                                            width: 84,
                                            height: 4,
                                            decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 279,
                child: Stack(
                    children: [
                        Positioned(
                            left: 42,
                            top: 24,
                            child: Container(
                                width: 226,
                                height: 221,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    spacing: 17,
                                    children: [
                                        Container(
                                            width: 166,
                                            height: 166,
                                            clipBehavior: Clip.antiAlias,
                                            decoration: BoxDecoration(),
                                            child: Stack(),
                                        ),
                                        Text(
                                            'New Strategy',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 30,
                                                fontFamily: 'Outfit',
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 303,
                            top: 18,
                            child: Container(
                                width: 226,
                                height: 234,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    spacing: 18,
                                    children: [
                                        Container(
                                            width: 166,
                                            height: 178,
                                            clipBehavior: Clip.antiAlias,
                                            decoration: BoxDecoration(),
                                            child: Stack(),
                                        ),
                                        Text(
                                            'View Stages',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 30,
                                                fontFamily: 'Outfit',
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 556,
                            top: 18,
                            child: Container(
                                width: 226,
                                height: 234,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    spacing: 18,
                                    children: [
                                        Container(
                                            width: 170,
                                            height: 178,
                                            clipBehavior: Clip.antiAlias,
                                            decoration: BoxDecoration(),
                                            child: Stack(),
                                        ),
                                        Text(
                                            'Randomizer',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 29,
                                                fontFamily: 'Outfit',
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 334,
                child: Stack(
                    children: [
                        Positioned(
                            left: 40,
                            top: 18,
                            child: Text(
                                'New Events',
                                style: TextStyle(
                                    color: const Color(0xFF181818),
                                    fontSize: 42,
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                ),
                            ),
                        ),
                        Positioned(
                            left: 312,
                            top: 37,
                            child: Text(
                                'GLOBAL | CN',
                                style: TextStyle(
                                    color: const Color(0xFF726E68),
                                    fontSize: 24,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w400,
                                ),
                            ),
                        ),
                        Positioned(
                            left: 40,
                            top: 73,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                            ),
                        ),
                        Positioned(
                            left: 124,
                            top: 73,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                            ),
                        ),
                        Positioned(
                            left: 208,
                            top: 73,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                            ),
                        ),
                        Positioned(
                            left: 40,
                            top: 101,
                            child: Container(
                                width: 606,
                                height: 202,
                                decoration: ShapeDecoration(
                                    image: DecorationImage(
                                        image: NetworkImage("https://placehold.co/606x202"),
                                        fit: BoxFit.fill,
                                    ),
                                    shape: RoundedRectangleBorder(
                                        side: BorderSide(
                                            width: 2,
                                            color: const Color(0xFFBA8530),
                                        ),
                                    ),
                                ),
                            ),
                        ),
                        Positioned(
                            left: 660,
                            top: 115,
                            child: Container(
                                width: 130,
                                height: 176,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(),
                                child: Stack(
                                    children: [
                                        Text(
                                            '11',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 25,
                                                fontFamily: 'Outfit',
                                                fontWeight: FontWeight.w700,
                                            ),
                                        ),
                                        Text(
                                            'New\nStrategies',
                                            style: TextStyle(
                                                color: const Color(0xFF181818),
                                                fontSize: 24,
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w400,
                                            ),
                                        ),
                                        Positioned(
                                            left: 0,
                                            top: 112,
                                            child: Text(
                                                '1.000',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 25,
                                                    fontFamily: 'Outfit',
                                                    fontWeight: FontWeight.w700,
                                                ),
                                            ),
                                        ),
                                        Positioned(
                                            left: 0,
                                            top: 147,
                                            child: Text(
                                                'Doctors',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 799,
                child: Stack(
                    children: [
                        Positioned(
                            left: 40,
                            top: 81,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                            ),
                        ),
                        Positioned(
                            left: 124,
                            top: 81,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                            ),
                        ),
                        Positioned(
                            left: 208,
                            top: 81,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                            ),
                        ),
                        Positioned(
                            left: 40,
                            top: 27,
                            child: Text(
                                'Trending',
                                style: TextStyle(
                                    color: const Color(0xFF181818),
                                    fontSize: 42,
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                ),
                            ),
                        ),
                        Positioned(
                            left: 40,
                            top: 114,
                            child: Container(
                                width: 692,
                                height: 654,
                                child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 23,
                                    children: [
                                        Container(
                                            width: 692,
                                            height: 203,
                                            decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                            child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Container(
                                                        width: 308,
                                                        height: 202,
                                                        decoration: BoxDecoration(
                                                            image: DecorationImage(
                                                                image: NetworkImage("https://placehold.co/308x202"),
                                                                fit: BoxFit.fill,
                                                            ),
                                                        ),
                                                    ),
                                                    Container(
                                                        width: 384,
                                                        height: 203,
                                                        child: Stack(
                                                            children: [
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 1,
                                                                    child: Text(
                                                                        'A Very Cool 1P Relay Clear',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 24,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 40,
                                                                    child: Container(
                                                                        width: 310,
                                                                        height: 83,
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 2,
                                                                            children: [
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 132,
                                                                    child: Container(
                                                                        width: 225,
                                                                        height: 26,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 42,
                                                                            children: [
                                                                                Text(
                                                                                    'ChaYoon',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                                Text(
                                                                                    'EA-EX-8',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 166,
                                                                    child: Container(
                                                                        width: 98,
                                                                        height: 37,
                                                                        decoration: ShapeDecoration(
                                                                            color: const Color(0xFFD9A441),
                                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                        ),
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                                Text(
                                                                                    '1P Relay',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w700,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 310,
                                                                    top: 150,
                                                                    child: Container(
                                                                        width: 74,
                                                                        height: 34,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            spacing: 6,
                                                                            children: [
                                                                                Container(
                                                                                    width: 33,
                                                                                    height: 33,
                                                                                    clipBehavior: Clip.antiAlias,
                                                                                    decoration: BoxDecoration(),
                                                                                    child: Stack(),
                                                                                ),
                                                                                Text(
                                                                                    '100',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                        Container(
                                            width: 692,
                                            height: 203,
                                            decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                            child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Container(
                                                        width: 308,
                                                        height: 202,
                                                        decoration: BoxDecoration(
                                                            image: DecorationImage(
                                                                image: NetworkImage("https://placehold.co/308x202"),
                                                                fit: BoxFit.fill,
                                                            ),
                                                        ),
                                                    ),
                                                    Container(
                                                        width: 384,
                                                        height: 203,
                                                        child: Stack(
                                                            children: [
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 1,
                                                                    child: Text(
                                                                        'A Very Cool 1P Relay Clear',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 24,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 40,
                                                                    child: Container(
                                                                        width: 310,
                                                                        height: 83,
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 2,
                                                                            children: [
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 132,
                                                                    child: Container(
                                                                        width: 225,
                                                                        height: 26,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 42,
                                                                            children: [
                                                                                Text(
                                                                                    'ChaYoon',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                                Text(
                                                                                    'EA-EX-8',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 166,
                                                                    child: Container(
                                                                        width: 98,
                                                                        height: 37,
                                                                        decoration: ShapeDecoration(
                                                                            color: const Color(0xFFD9A441),
                                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                        ),
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                                Text(
                                                                                    '1P Relay',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w700,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 310,
                                                                    top: 150,
                                                                    child: Container(
                                                                        width: 74,
                                                                        height: 34,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            spacing: 6,
                                                                            children: [
                                                                                Container(
                                                                                    width: 33,
                                                                                    height: 33,
                                                                                    clipBehavior: Clip.antiAlias,
                                                                                    decoration: BoxDecoration(),
                                                                                    child: Stack(),
                                                                                ),
                                                                                Text(
                                                                                    '100',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                        Container(
                                            width: 692,
                                            height: 203,
                                            decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                            child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                mainAxisAlignment: MainAxisAlignment.start,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    Container(
                                                        width: 308,
                                                        height: 202,
                                                        decoration: BoxDecoration(
                                                            image: DecorationImage(
                                                                image: NetworkImage("https://placehold.co/308x202"),
                                                                fit: BoxFit.fill,
                                                            ),
                                                        ),
                                                    ),
                                                    Container(
                                                        width: 384,
                                                        height: 203,
                                                        child: Stack(
                                                            children: [
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 1,
                                                                    child: Text(
                                                                        'A Very Cool 1P Relay Clear',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 24,
                                                                            fontFamily: 'Inter',
                                                                            fontWeight: FontWeight.w700,
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 40,
                                                                    child: Container(
                                                                        width: 310,
                                                                        height: 83,
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 2,
                                                                            children: [
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                                Container(
                                                                                    width: 310,
                                                                                    height: 41,
                                                                                    child: Row(
                                                                                        mainAxisSize: MainAxisSize.min,
                                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                                        spacing: 5.80,
                                                                                        children: [
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                            Container(
                                                                                                width: 38,
                                                                                                height: 40,
                                                                                                decoration: ShapeDecoration(
                                                                                                    image: DecorationImage(
                                                                                                        image: NetworkImage("https://placehold.co/38x40"),
                                                                                                        fit: BoxFit.fill,
                                                                                                    ),
                                                                                                    shape: OvalBorder(),
                                                                                                ),
                                                                                            ),
                                                                                        ],
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 132,
                                                                    child: Container(
                                                                        width: 225,
                                                                        height: 26,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                                            spacing: 42,
                                                                            children: [
                                                                                Text(
                                                                                    'ChaYoon',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                                Text(
                                                                                    'EA-EX-8',
                                                                                    style: TextStyle(
                                                                                        color: const Color(0xFF2F2D29),
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 20,
                                                                    top: 166,
                                                                    child: Container(
                                                                        width: 98,
                                                                        height: 37,
                                                                        decoration: ShapeDecoration(
                                                                            color: const Color(0xFFD9A441),
                                                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                        ),
                                                                        child: Column(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            children: [
                                                                                Text(
                                                                                    '1P Relay',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w700,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                                Positioned(
                                                                    left: 310,
                                                                    top: 150,
                                                                    child: Container(
                                                                        width: 74,
                                                                        height: 34,
                                                                        child: Row(
                                                                            mainAxisSize: MainAxisSize.min,
                                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                                            spacing: 6,
                                                                            children: [
                                                                                Container(
                                                                                    width: 33,
                                                                                    height: 33,
                                                                                    clipBehavior: Clip.antiAlias,
                                                                                    decoration: BoxDecoration(),
                                                                                    child: Stack(),
                                                                                ),
                                                                                Text(
                                                                                    '100',
                                                                                    style: TextStyle(
                                                                                        color: Colors.black,
                                                                                        fontSize: 20,
                                                                                        fontFamily: 'Inter',
                                                                                        fontWeight: FontWeight.w400,
                                                                                    ),
                                                                                ),
                                                                            ],
                                                                        ),
                                                                    ),
                                                                ),
                                                            ],
                                                        ),
                                                    ),
                                                ],
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 148,
                child: Stack(
                    children: [
                        Positioned(
                            left: 36,
                            top: 20,
                            child: Text(
                                'Recommended',
                                style: TextStyle(
                                    color: const Color(0xFF181818),
                                    fontSize: 42,
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                ),
                            ),
                        ),
                        Positioned(
                            left: 36,
                            top: 86,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                            ),
                        ),
                        Positioned(
                            left: 120,
                            top: 86,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                            ),
                        ),
                        Positioned(
                            left: 204,
                            top: 86,
                            child: Container(
                                width: 84,
                                height: 4,
                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                            ),
                        ),
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                child: Stack(
                    children: [
                        Positioned(
                            left: 28,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 8,
                                            top: 0,
                                            child: Container(
                                                width: 122,
                                                height: 130,
                                                decoration: ShapeDecoration(
                                                    color: const Color(0xFFB3643B),
                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                ),
                                            ),
                                        ),
                                        Positioned(
                                            left: 41,
                                            top: 13,
                                            child: Container(
                                                width: 56,
                                                height: 62,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 35.50,
                                            top: 84,
                                            child: Text(
                                                'Home',
                                                style: TextStyle(
                                                    color: const Color(0xFFF5EDDD),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 199,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 31,
                                            top: 10,
                                            child: Container(
                                                width: 76,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 26,
                                            top: 89,
                                            child: Text(
                                                'Planner',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 349,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 49,
                                            top: 10,
                                            child: Container(
                                                width: 40,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 29.50,
                                            top: 89,
                                            child: Text(
                                                'Search',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 512,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 34,
                                            top: 10,
                                            child: Container(
                                                width: 70,
                                                height: 74,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 11,
                                            top: 90,
                                            child: Text(
                                                'Strategies',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                        Positioned(
                            left: 674,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 49.50,
                                            top: 9,
                                            child: Container(
                                                width: 39,
                                                height: 76,
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(),
                                                child: Stack(),
                                            ),
                                        ),
                                        Positioned(
                                            left: 32.50,
                                            top: 90,
                                            child: Text(
                                                'Profile',
                                                style: TextStyle(
                                                    color: const Color(0xFF181818),
                                                    fontSize: 24,
                                                    fontFamily: 'Inter',
                                                    fontWeight: FontWeight.w400,
                                                ),
                                            ),
                                        ),
                                    ],
                                ),
                            ),
                        ),
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Dashboard',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'New Strategy',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 30,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'View Stages',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 30,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Randomizer',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 29,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'New Events',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'GLOBAL | CN',
    style: TextStyle(
        color: const Color(0xFF726E68),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '11',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'New\nStrategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1.000',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Doctors',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Trending',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'A Very Cool 1P Relay Clear',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ChaYoon',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'EA-EX-8',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '100',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'A Very Cool 1P Relay Clear',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ChaYoon',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'EA-EX-8',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '100',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'A Very Cool 1P Relay Clear',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ChaYoon',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'EA-EX-8',
    style: TextStyle(
        color: const Color(0xFF2F2D29),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '100',
    style: TextStyle(
        color: Colors.black,
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Recommended',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Home',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Planner',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Search',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Profile',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
);
  }
}
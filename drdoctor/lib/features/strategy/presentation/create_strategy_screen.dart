Container(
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
                            'Create & Publish',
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
                        Positioned(
                            left: 602,
                            top: 39,
                            child: Container(
                                width: 170,
                                height: 44,
                                clipBehavior: Clip.antiAlias,
                                decoration: ShapeDecoration(
                                    color: const Color(0xFFEBE1CE),
                                    shape: RoundedRectangleBorder(
                                        side: BorderSide(
                                            width: 2,
                                            color: const Color(0xFFBA8530),
                                        ),
                                    ),
                                ),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                        Text(
                                            'UNPUBLISHED',
                                            style: TextStyle(
                                                color: const Color(0xFF802521),
                                                fontSize: 18,
                                                fontFamily: 'Inter',
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 1.15,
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
                height: 1560,
                padding: const EdgeInsets.only(top: 35, left: 52, right: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 37,
                    children: [
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 12,
                                            children: [
                                                Container(
                                                    width: 46,
                                                    height: 42,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                '01',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 22,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Text(
                                                    'Plan Details',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 36,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Text(
                                                    'Strategy title',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 25,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 76,
                                                    padding: const EdgeInsets.only(left: 26, right: 24),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 12,
                                                        children: [
                                                            Text(
                                                                'EA-EX-8 · Relay Practice',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Text(
                                                    'Description',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 25,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 128,
                                                    padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 17),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            SizedBox(
                                                                width: 652,
                                                                child: Text(
                                                                    'Start with Myrtle to build DP. Use Texas to cover the first rush, then swap in Amiya for the armored wave. The showcase follows the order of each swap.',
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
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 12,
                                            children: [
                                                Container(
                                                    width: 46,
                                                    height: 42,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                '02',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 22,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Text(
                                                    'Showcase',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 36,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Video showcase URL',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 25,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 76,
                                                    padding: const EdgeInsets.only(left: 26, right: 24),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 8,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                            borderRadius: BorderRadius.circular(9),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 12,
                                                        children: [
                                                            Text(
                                                                'Paste a video link',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF6E6A61),
                                                                    fontSize: 24,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: 32,
                                                                height: 32,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Text(
                                                    'Supported: YouTube and Bilibili',
                                                    style: TextStyle(
                                                        color: const Color(0xFF423F37),
                                                        fontSize: 20,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w400,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Text(
                                                    'Strategy thumbnail',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 25,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 207,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 22,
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
                                                            Expanded(
                                                                child: Container(
                                                                    padding: const EdgeInsets.only(right: 20),
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Column(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        spacing: 11,
                                                                        children: [
                                                                            Text(
                                                                                'Cover image',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF181818),
                                                                                    fontSize: 26,
                                                                                    fontFamily: 'Outfit',
                                                                                    fontWeight: FontWeight.w700,
                                                                                ),
                                                                            ),
                                                                            Text(
                                                                                'Shown on your strategy card.',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF423F37),
                                                                                    fontSize: 22,
                                                                                    fontFamily: 'Inter',
                                                                                    fontWeight: FontWeight.w400,
                                                                                ),
                                                                            ),
                                                                            Container(
                                                                                width: 240,
                                                                                height: 53,
                                                                                padding: const EdgeInsets.symmetric(horizontal: 13),
                                                                                clipBehavior: Clip.antiAlias,
                                                                                decoration: ShapeDecoration(
                                                                                    color: const Color(0xFFF5EDDD),
                                                                                    shape: RoundedRectangleBorder(
                                                                                        side: BorderSide(
                                                                                            width: 3,
                                                                                            color: const Color(0xFFB3643B),
                                                                                        ),
                                                                                        borderRadius: BorderRadius.circular(8),
                                                                                    ),
                                                                                ),
                                                                                child: Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                                    spacing: 10,
                                                                                    children: [
                                                                                        Container(
                                                                                            width: 32,
                                                                                            height: 32,
                                                                                            clipBehavior: Clip.antiAlias,
                                                                                            decoration: BoxDecoration(),
                                                                                            child: Stack(),
                                                                                        ),
                                                                                        Text(
                                                                                            'Upload thumbnail',
                                                                                            style: TextStyle(
                                                                                                color: const Color(0xFF181818),
                                                                                                fontSize: 21,
                                                                                                fontFamily: 'Inter',
                                                                                                fontWeight: FontWeight.w700,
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
                                            ],
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 12,
                                            children: [
                                                Container(
                                                    width: 46,
                                                    height: 42,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                '03',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 22,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Text(
                                                    'Squad & Tags',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 36,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Operators',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 25,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Text(
                                                                '3 selected',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 20,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 10,
                                                        children: [
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 13,
                                                                    left: 15,
                                                                    right: 12,
                                                                    bottom: 13,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            'Texas',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 13,
                                                                    left: 15,
                                                                    right: 12,
                                                                    bottom: 13,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            'Myrtle',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 13,
                                                                    left: 15,
                                                                    right: 12,
                                                                    bottom: 13,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFEBE1CE),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            'Amiya',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 12,
                                                                    left: 14,
                                                                    right: 17,
                                                                    bottom: 12,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 3,
                                                                            color: const Color(0xFFB3643B),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(8),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Container(
                                                                            width: 24,
                                                                            height: 24,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'Add operator',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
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
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 9,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                'Tags',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 25,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                            Text(
                                                                '2 selected',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 20,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        spacing: 10,
                                                        children: [
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 13,
                                                                    left: 15,
                                                                    right: 12,
                                                                    bottom: 13,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFD9A441),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            '1P Relay',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 13,
                                                                    left: 15,
                                                                    right: 12,
                                                                    bottom: 13,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFD9A441),
                                                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Text(
                                                                            'No Hit',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            width: 20,
                                                                            height: 20,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Container(
                                                                padding: const EdgeInsets.only(
                                                                    top: 12,
                                                                    left: 14,
                                                                    right: 17,
                                                                    bottom: 12,
                                                                ),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: ShapeDecoration(
                                                                    color: const Color(0xFFF5EDDD),
                                                                    shape: RoundedRectangleBorder(
                                                                        side: BorderSide(
                                                                            width: 3,
                                                                            color: const Color(0xFFB3643B),
                                                                        ),
                                                                        borderRadius: BorderRadius.circular(8),
                                                                    ),
                                                                ),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 8,
                                                                    children: [
                                                                        Container(
                                                                            width: 24,
                                                                            height: 24,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'Add tag',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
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
                                ],
                            ),
                        ),
                        Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 18,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 12,
                                            children: [
                                                Container(
                                                    width: 46,
                                                    height: 42,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        crossAxisAlignment: CrossAxisAlignment.center,
                                                        children: [
                                                            Text(
                                                                '04',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 22,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Text(
                                                    'Visibility',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 36,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 16,
                                            children: [
                                                Container(
                                                    width: 352,
                                                    height: 128,
                                                    padding: const EdgeInsets.only(top: 19, left: 20, right: 20),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFEBE1CE),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 4,
                                                                color: const Color(0xFF5C7F70),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 11,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 10,
                                                                    children: [
                                                                        Container(
                                                                            width: 28,
                                                                            height: 28,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'Public',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 28,
                                                                                fontFamily: 'Outfit',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Container(
                                                                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: ShapeDecoration(
                                                                                color: const Color(0xFFF5EDDD),
                                                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                                            ),
                                                                            child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                mainAxisAlignment: MainAxisAlignment.start,
                                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                                children: [
                                                                                    Text(
                                                                                        'DEFAULT',
                                                                                        style: TextStyle(
                                                                                            color: const Color(0xFF423F37),
                                                                                            fontSize: 15,
                                                                                            fontFamily: 'Inter',
                                                                                            fontWeight: FontWeight.w700,
                                                                                        ),
                                                                                    ),
                                                                                ],
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Text(
                                                                'Anyone can find and view it.',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 21,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: 352,
                                                    height: 128,
                                                    padding: const EdgeInsets.only(top: 19, left: 20, right: 20),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFF5EDDD),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 2,
                                                                color: const Color(0xFFBA8530),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 11,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 10,
                                                                    children: [
                                                                        Container(
                                                                            width: 28,
                                                                            height: 28,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                        Text(
                                                                            'Private',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 28,
                                                                                fontFamily: 'Outfit',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Text(
                                                                'Only you can view it.',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF423F37),
                                                                    fontSize: 21,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w400,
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
                    ],
                ),
            ),
            Container(
                width: double.infinity,
                height: 160,
                padding: const EdgeInsets.symmetric(horizontal: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    spacing: 16,
                    children: [
                        Container(
                            width: 200,
                            height: 76,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFFF5EDDD),
                                shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 3,
                                        color: const Color(0xFFB3643B),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                ),
                            ),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                    Text(
                                        'Cancel',
                                        style: TextStyle(
                                            color: const Color(0xFF181818),
                                            fontSize: 28,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
                                        ),
                                    ),
                                ],
                            ),
                        ),
                        Container(
                            width: 504,
                            height: 76,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFF5C7F70),
                                shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 2,
                                        color: const Color(0xFFBA8530),
                                    ),
                                ),
                            ),
                            child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                    Text(
                                        'Publish plan',
                                        style: TextStyle(
                                            color: const Color(0xFF181818),
                                            fontSize: 28,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w700,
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
)

Text(
    'Create & Publish',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'UNPUBLISHED',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.15,
    ),
)
// ---
Text(
    '01',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 22,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Plan Details',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 36,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Strategy title',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'EA-EX-8 · Relay Practice',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Description',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Start with Myrtle to build DP. Use Texas to cover the first rush, then swap in Amiya for the armored wave. The showcase follows the order of each swap.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '02',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 22,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Showcase',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 36,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Video showcase URL',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Paste a video link',
    style: TextStyle(
        color: const Color(0xFF6E6A61),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Supported: YouTube and Bilibili',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategy thumbnail',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Cover image',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Shown on your strategy card.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Upload thumbnail',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '03',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 22,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Squad & Tags',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 36,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Operators',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '3 selected',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Texas',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Myrtle',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Amiya',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Add operator',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Tags',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 25,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '2 selected',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '1P Relay',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'No Hit',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Add tag',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '04',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 22,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Visibility',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 36,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Public',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'DEFAULT',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 15,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Anyone can find and view it.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Private',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Only you can view it.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Cancel',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Publish plan',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
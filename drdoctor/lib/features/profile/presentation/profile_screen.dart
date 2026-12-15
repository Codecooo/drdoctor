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
                            'Profile',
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
                height: 1560,
                padding: const EdgeInsets.only(top: 36, left: 52, right: 52),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(),
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 38,
                    children: [
                        Container(
                            width: double.infinity,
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
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        height: 60,
                                        padding: const EdgeInsets.symmetric(horizontal: 26),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Text(
                                                    'RHODES ISLAND  /  DOCTOR DOSSIER',
                                                    style: TextStyle(
                                                        color: const Color(0xFFF5EDDD),
                                                        fontSize: 23,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.15,
                                                    ),
                                                ),
                                                Text(
                                                    'DD–0142',
                                                    style: TextStyle(
                                                        color: const Color(0xFFF5EDDD),
                                                        fontSize: 22,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.25,
                                                    ),
                                                ),
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            spacing: 24,
                                            children: [
                                                Container(
                                                    padding: const EdgeInsets.all(5),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: ShapeDecoration(
                                                        color: const Color(0xFFF5EDDD),
                                                        shape: RoundedRectangleBorder(
                                                            side: BorderSide(
                                                                width: 3,
                                                                color: const Color(0xFFB3643B),
                                                            ),
                                                        ),
                                                    ),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: 132,
                                                                height: 132,
                                                                decoration: BoxDecoration(
                                                                    image: DecorationImage(
                                                                        image: NetworkImage("https://placehold.co/132x132"),
                                                                        fit: BoxFit.fill,
                                                                    ),
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Expanded(
                                                    child: Container(
                                                        clipBehavior: Clip.antiAlias,
                                                        decoration: BoxDecoration(),
                                                        child: Column(
                                                            mainAxisSize: MainAxisSize.min,
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            spacing: 6,
                                                            children: [
                                                                Text(
                                                                    'ChaYoon',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF181818),
                                                                        fontSize: 54,
                                                                        fontFamily: 'Outfit',
                                                                        fontWeight: FontWeight.w700,
                                                                    ),
                                                                ),
                                                                Text(
                                                                    '@chayoon  ·  Global',
                                                                    style: TextStyle(
                                                                        color: const Color(0xFF423F37),
                                                                        fontSize: 24,
                                                                        fontFamily: 'Inter',
                                                                        fontWeight: FontWeight.w400,
                                                                    ),
                                                                ),
                                                                SizedBox(
                                                                    width: 492,
                                                                    child: Text(
                                                                        'Relay clears, low-op runs, and notes anyone can follow.',
                                                                        style: TextStyle(
                                                                            color: const Color(0xFF181818),
                                                                            fontSize: 23,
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
                                        height: 2,
                                        decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        height: 65,
                                        padding: const EdgeInsets.symmetric(horizontal: 26),
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                                Text(
                                                    'MEMBER SINCE  OCT 2024',
                                                    style: TextStyle(
                                                        color: const Color(0xFF802521),
                                                        fontSize: 20,
                                                        fontFamily: 'Inter',
                                                        fontWeight: FontWeight.w700,
                                                        letterSpacing: 1.25,
                                                    ),
                                                ),
                                                Container(
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 3,
                                                        children: [
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFFB3643B)),
                                                            ),
                                                            Container(
                                                                width: 3,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 6,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 4,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFFB3643B)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 3,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 6,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 3,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFFB3643B)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 4,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 3,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
                                                            ),
                                                            Container(
                                                                width: 5,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFFB3643B)),
                                                            ),
                                                            Container(
                                                                width: 2,
                                                                height: 24,
                                                                decoration: BoxDecoration(color: const Color(0xFF423F37)),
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
                                children: [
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
                                                    width: 229.33,
                                                    height: 119,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF5C7F70)),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                padding: const EdgeInsets.only(top: 10, left: 18),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Column(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            '12',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 39,
                                                                                fontFamily: 'Outfit',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            'Strategies',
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
                                                Container(
                                                    width: 229.33,
                                                    height: 119,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFF802521)),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                padding: const EdgeInsets.only(top: 10, left: 18),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Column(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            '7',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 39,
                                                                                fontFamily: 'Outfit',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            'Forks made',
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
                                                Container(
                                                    width: 229.33,
                                                    height: 119,
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(color: const Color(0xFFEBE1CE)),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                            Container(
                                                                width: double.infinity,
                                                                height: 4,
                                                                decoration: BoxDecoration(color: const Color(0xFFBA8530)),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                padding: const EdgeInsets.only(top: 10, left: 18),
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Column(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.start,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    children: [
                                                                        Text(
                                                                            '248',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 39,
                                                                                fontFamily: 'Outfit',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            'Stars earned',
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
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(),
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 19,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 5,
                                            children: [
                                                Text(
                                                    'Strategies',
                                                    style: TextStyle(
                                                        color: const Color(0xFF181818),
                                                        fontSize: 42,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                Container(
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
                                            spacing: 14,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    height: 96,
                                                    padding: const EdgeInsets.symmetric(horizontal: 19),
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
                                                        spacing: 18,
                                                        children: [
                                                            Container(
                                                                width: 58,
                                                                height: 58,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(color: const Color(0xFFF5EDDD)),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                        Container(
                                                                            width: 35.95,
                                                                            height: 38,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Expanded(
                                                                child: Container(
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Column(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        spacing: 2,
                                                                        children: [
                                                                            Text(
                                                                                'My Strategies / Plans',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF181818),
                                                                                    fontSize: 28,
                                                                                    fontFamily: 'Outfit',
                                                                                    fontWeight: FontWeight.w700,
                                                                                ),
                                                                            ),
                                                                            Text(
                                                                                'Browse the plans you’ve shared.',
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
                                                            ),
                                                            Container(
                                                                width: 26,
                                                                height: 26,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    height: 96,
                                                    padding: const EdgeInsets.symmetric(horizontal: 19),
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
                                                        spacing: 18,
                                                        children: [
                                                            Container(
                                                                width: 58,
                                                                height: 58,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(color: const Color(0xFFF5EDDD)),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    children: [
                                                                        Container(
                                                                            width: 38,
                                                                            height: 38,
                                                                            clipBehavior: Clip.antiAlias,
                                                                            decoration: BoxDecoration(),
                                                                            child: Stack(),
                                                                        ),
                                                                    ],
                                                                ),
                                                            ),
                                                            Expanded(
                                                                child: Container(
                                                                    clipBehavior: Clip.antiAlias,
                                                                    decoration: BoxDecoration(),
                                                                    child: Column(
                                                                        mainAxisSize: MainAxisSize.min,
                                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                                        spacing: 2,
                                                                        children: [
                                                                            Text(
                                                                                'Starred Strategies',
                                                                                style: TextStyle(
                                                                                    color: const Color(0xFF181818),
                                                                                    fontSize: 28,
                                                                                    fontFamily: 'Outfit',
                                                                                    fontWeight: FontWeight.w700,
                                                                                ),
                                                                            ),
                                                                            Text(
                                                                                'Revisit the clears you’ve saved.',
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
                                                            ),
                                                            Container(
                                                                width: 26,
                                                                height: 26,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Stack(),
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
                                spacing: 20,
                                children: [
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: BoxDecoration(),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            spacing: 5,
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
                                                                'Account & App Info',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF181818),
                                                                    fontSize: 42,
                                                                    fontFamily: 'Outfit',
                                                                    fontWeight: FontWeight.w700,
                                                                ),
                                                            ),
                                                        ],
                                                    ),
                                                ),
                                                Container(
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
                                            ],
                                        ),
                                    ),
                                    Container(
                                        width: double.infinity,
                                        clipBehavior: Clip.antiAlias,
                                        decoration: ShapeDecoration(
                                            color: const Color(0xFFEBE1CE),
                                            shape: RoundedRectangleBorder(
                                                side: BorderSide(
                                                    width: 2,
                                                    color: const Color(0xFFDACAAF),
                                                ),
                                            ),
                                        ),
                                        child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment: MainAxisAlignment.start,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                                Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 8,
                                                        children: [
                                                            Text(
                                                                'ACCOUNT',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 18,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                    letterSpacing: 1.35,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 12,
                                                                    children: [
                                                                        Text(
                                                                            'Email',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            'chayoon@example.com',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 22,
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
                                                    height: 2,
                                                    decoration: BoxDecoration(color: const Color(0xFFDACAAF)),
                                                ),
                                                Container(
                                                    width: double.infinity,
                                                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                                    clipBehavior: Clip.antiAlias,
                                                    decoration: BoxDecoration(),
                                                    child: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        mainAxisAlignment: MainAxisAlignment.start,
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        spacing: 8,
                                                        children: [
                                                            Text(
                                                                'APP INFO',
                                                                style: TextStyle(
                                                                    color: const Color(0xFF802521),
                                                                    fontSize: 18,
                                                                    fontFamily: 'Inter',
                                                                    fontWeight: FontWeight.w700,
                                                                    letterSpacing: 1.35,
                                                                ),
                                                            ),
                                                            Container(
                                                                width: double.infinity,
                                                                clipBehavior: Clip.antiAlias,
                                                                decoration: BoxDecoration(),
                                                                child: Row(
                                                                    mainAxisSize: MainAxisSize.min,
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 12,
                                                                    children: [
                                                                        Text(
                                                                            'App name',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            'DrDoctor',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 22,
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
                                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                                    spacing: 12,
                                                                    children: [
                                                                        Text(
                                                                            'Version',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF181818),
                                                                                fontSize: 22,
                                                                                fontFamily: 'Inter',
                                                                                fontWeight: FontWeight.w700,
                                                                            ),
                                                                        ),
                                                                        Text(
                                                                            '0.1.0',
                                                                            style: TextStyle(
                                                                                color: const Color(0xFF423F37),
                                                                                fontSize: 22,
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
                                    Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.only(
                                            top: 13,
                                            left: 20,
                                            right: 20,
                                            bottom: 14,
                                        ),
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
                                            spacing: 6,
                                            children: [
                                                Text(
                                                    'Unofficial fan project',
                                                    style: TextStyle(
                                                        color: const Color(0xFF802521),
                                                        fontSize: 23,
                                                        fontFamily: 'Outfit',
                                                        fontWeight: FontWeight.w700,
                                                    ),
                                                ),
                                                SizedBox(
                                                    width: 676,
                                                    child: Text(
                                                        'DrDoctor is not affiliated with Hypergryph (HG) or Yostar. Arknights and related assets belong to their respective rights holders.',
                                                        style: TextStyle(
                                                            color: const Color(0xFF423F37),
                                                            fontSize: 21,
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
                        Container(
                            width: double.infinity,
                            height: 74,
                            clipBehavior: Clip.antiAlias,
                            decoration: ShapeDecoration(
                                color: const Color(0xFFF5EDDD),
                                shape: RoundedRectangleBorder(
                                    side: BorderSide(
                                        width: 3,
                                        color: const Color(0xFF802521),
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
                                        'Log out',
                                        style: TextStyle(
                                            color: const Color(0xFF802521),
                                            fontSize: 26,
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w700,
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
                decoration: BoxDecoration(color: const Color(0xFFE7D3C9)),
                child: Stack(
                    children: [
                        Positioned(
                            left: 8,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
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
                            left: 176,
                            top: 16,
                            child: Container(
                                width: 138,
                                height: 130,
                                child: Stack(
                                    children: [
                                        Positioned(
                                            left: 31,
                                            top: 7,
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
                            left: 343,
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
                            left: 506,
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
                            left: 668,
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
                                            top: 85,
                                            child: Text(
                                                'Profile',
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
                    ],
                ),
            ),
        ],
    ),
)

Text(
    'Profile',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'RHODES ISLAND  /  DOCTOR DOSSIER',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 23,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.15,
    ),
)
// ---
Text(
    'DD–0142',
    style: TextStyle(
        color: const Color(0xFFF5EDDD),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.25,
    ),
)
// ---
Text(
    'ChaYoon',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 54,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '@chayoon  ·  Global',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Relay clears, low-op runs, and notes anyone can follow.',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 23,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'MEMBER SINCE  OCT 2024',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 20,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.25,
    ),
)
// ---
Text(
    '12',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 39,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Strategies',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '7',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 39,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Forks made',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    '248',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 39,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Stars earned',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'My Strategies / Plans',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Browse the plans you’ve shared.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Starred Strategies',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 28,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Revisit the clears you’ve saved.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Account & App Info',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 42,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'ACCOUNT',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.35,
    ),
)
// ---
Text(
    'Email',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'chayoon@example.com',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'APP INFO',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 18,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
        letterSpacing: 1.35,
    ),
)
// ---
Text(
    'App name',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'DrDoctor',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Version',
    style: TextStyle(
        color: const Color(0xFF181818),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    '0.1.0',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 22,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Unofficial fan project',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 23,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'DrDoctor is not affiliated with Hypergryph (HG) or Yostar. Arknights and related assets belong to their respective rights holders.',
    style: TextStyle(
        color: const Color(0xFF423F37),
        fontSize: 21,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
// ---
Text(
    'Log out',
    style: TextStyle(
        color: const Color(0xFF802521),
        fontSize: 26,
        fontFamily: 'Outfit',
        fontWeight: FontWeight.w700,
    ),
)
// ---
Text(
    'Home',
    style: TextStyle(
        color: const Color(0xFF181818),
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
        color: const Color(0xFFF5EDDD),
        fontSize: 24,
        fontFamily: 'Inter',
        fontWeight: FontWeight.w400,
    ),
)
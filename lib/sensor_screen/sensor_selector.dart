import 'package:flutter/material.dart';
import 'package:flutter_swiper/flutter_swiper.dart';

import '../theme.dart';
import '../device_info.dart';

class SensorSelector extends StatefulWidget {
  final Function indexChanged;
  final List<Sensor> sensor;
  SensorSelector({this.indexChanged, this.sensor});
  @override
  _SensorSelectorState createState() => _SensorSelectorState();
}

class _SensorSelectorState extends State<SensorSelector> {
  int _swiperIndex = 0;

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    return Container(
      height: _screenHeight * 0.115,
      child: Swiper(
        control: SwiperControl(color: Colors.transparent, disableColor: Colors.transparent, size: 50),
        itemCount: widget.sensor.length,
        loop: false,
        viewportFraction: 0.37,
        scale: 0.5,
        fade: 0.2,
        itemBuilder: (BuildContext context, int index) {
          bool isMainItem = _swiperIndex == index;
          return Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 6.0,
              horizontal: 3.0,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15.0),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: isMainItem
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: _screenHeight * 0.1 * 0.34,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(15.0),
                              topRight: Radius.circular(15.0),
                            ),
                            color: AppTheme.mainColor,
                          ),
                          child: Text(
                            widget.sensor[index].getSensorTitle(),
                            style: TextStyle(
                              fontFamily: 'WorkSans',
                              fontSize: _screenHeight * 0.02,
                            ),
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'US AQI',
                              style: TextStyle(
                                fontFamily: 'WorkSans',
                                fontSize: _screenHeight * 0.013,
                              ),
                            ),
                            Text(
                              widget.sensor[index].aqi.toString(),
                              style: TextStyle(
                                fontFamily: 'WorkSans',
                                fontSize: _screenHeight * 0.038,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Center(
                      child: Text(
                        widget.sensor[index].getSensorTitle(),
                        style: TextStyle(
                          fontFamily: 'WorkSans',
                          fontSize: _screenHeight * 0.02,
                        ),
                      ),
                    ),
            ),
          );
        },
        onIndexChanged: (int index) {
          _swiperIndex = index;
          widget.indexChanged(index);
        },
      ),
    );
  }
}

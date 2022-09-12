import 'package:flutter/material.dart';
import 'package:flutter_swiper/flutter_swiper.dart';
import 'package:marquee_widget/marquee_widget.dart';
import 'package:open_file/open_file.dart';

import '../theme.dart';
import '../device_info.dart';
import '../communication.dart';
import '../defines.dart';

class SensorSelector extends StatefulWidget {
  final Function indexChanged;
  final List<Sensor> sensor;
  final Communication com;
  final bool loadingFailed;
  SensorSelector({this.indexChanged, this.sensor, this.loadingFailed, Communication communication}) : com = communication;
  @override
  _SensorSelectorState createState() => _SensorSelectorState();
}

class _SensorSelectorState extends State<SensorSelector> {
  int _swiperIndex = 0;
  bool _download = false, _isTablet = false;

  @override
  Widget build(BuildContext context) {
    double _screenHeight = MediaQuery.of(context).size.height;
    _isTablet = Defines.checkisTablet(context);
    return Container(
      height: _screenHeight * 0.115,
      child: Swiper(
        control: SwiperControl(color: Colors.transparent, disableColor: Colors.transparent, size: 50),
        itemCount: widget.sensor.length,
        loop: false,
        viewportFraction: _isTablet ? 0.25 : 0.37,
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
                          child: (widget.com.getUserRole() != 'user')
                              ? PopupMenuButton(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      if (_download)
                                        Container(
                                          height: _screenHeight * 0.1 * 0.2,
                                          width: _screenHeight * 0.1 * 0.2,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.0,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                          ),
                                        ),
                                      Container(
                                        width: _isTablet ? _screenHeight * 0.23 : _screenHeight * 0.13,
                                        height: _screenHeight * 0.025,
                                        alignment: Alignment.center,
                                        child: Marquee(
                                          child: Row(
                                            children: [
                                              if (widget.loadingFailed)
                                                Container(
                                                  width: _screenHeight * 0.01,
                                                  height: _screenHeight * 0.01,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: Color(0xFFF73A61),
                                                  ),
                                                ),
                                              if (widget.loadingFailed)
                                                VerticalDivider(
                                                  color: Colors.transparent,
                                                  width: _screenHeight * 0.01,
                                                ),
                                              Text(
                                                widget.sensor[index].getSensorTitle(),
                                                style: TextStyle(
                                                  fontFamily: 'WorkSans',
                                                  fontSize: _screenHeight * 0.02,
                                                ),
                                              ),
                                            ],
                                          ),
                                          animationDuration: Duration(seconds: 3),
                                          pauseDuration: Duration(seconds: 1),
                                          directionMarguee: DirectionMarguee.oneDirection,
                                          autoRepeat: true,
                                          forwardAnimation: Curves.easeInOut,
                                        ),
                                      ),
                                    ],
                                  ),
                                  icon: null,
                                  onSelected: (value) {
                                    if (value == 'log') {
                                      setState(() {
                                        _download = true;
                                      });
                                      widget.com.downloadLog(widget.sensor[index]).then((value) {
                                        if (value != null) {
                                          if (mounted) {
                                            setState(() {
                                              _download = false;
                                            });
                                            fileDownloaded(value);
                                          }
                                        } else {
                                          showError('Failed to download log!');
                                        }
                                      });
                                    } else if (widget.com.getConnectionType() == Connection.local)
                                      widget.com.resetSensorLife(widget.sensor[index], value);
                                    else
                                      showError("Can't change system state!");
                                  },
                                  itemBuilder: (BuildContext context) => [
                                    PopupMenuItem(
                                      padding: EdgeInsets.all(5),
                                      value: 'PMx',
                                      child: Text('Reset PMx'),
                                    ),
                                    PopupMenuItem(
                                      padding: EdgeInsets.all(5),
                                      value: 'VOC',
                                      child: Text('Reset VOC'),
                                    ),
                                    PopupMenuItem(
                                      padding: EdgeInsets.all(5),
                                      value: 'CO2',
                                      child: Text('Reset CO2'),
                                    ),
                                    PopupMenuItem(
                                      padding: EdgeInsets.all(5),
                                      value: 'log',
                                      child: Text('Download sensor log'),
                                    ),
                                  ],
                                )
                              : Container(
                                  width: _isTablet ? _screenHeight * 0.23 : _screenHeight * 0.13,
                                  height: _screenHeight * 0.025,
                                  alignment: Alignment.center,
                                  child: Marquee(
                                    child: Row(
                                      children: [
                                        if (widget.loadingFailed)
                                          Container(
                                            width: _screenHeight * 0.01,
                                            height: _screenHeight * 0.01,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(0xFFF73A61),
                                            ),
                                          ),
                                        if (widget.loadingFailed)
                                          VerticalDivider(
                                            color: Colors.transparent,
                                            width: _screenHeight * 0.01,
                                          ),
                                        Text(
                                          widget.sensor[index].getSensorTitle(),
                                          style: TextStyle(
                                            fontFamily: 'WorkSans',
                                            fontSize: _screenHeight * 0.02,
                                          ),
                                        ),
                                      ],
                                    ),
                                    animationDuration: Duration(seconds: 3),
                                    pauseDuration: Duration(seconds: 1),
                                    directionMarguee: DirectionMarguee.oneDirection,
                                    autoRepeat: true,
                                    forwardAnimation: Curves.easeInOut,
                                  ),
                                ),
                        ),
                        Expanded(
                          child: Tooltip(
                            verticalOffset: -20,
                            margin: EdgeInsets.only(left: 175),
                            message:
                                'PMx: ${widget.sensor[index].pmxLife}%\nVOC: ${widget.sensor[index].vocLife}%\nCO2: ${widget.sensor[index].co2Life}%',
                            child: Column(
                              mainAxisAlignment: _isTablet ? MainAxisAlignment.spaceEvenly : MainAxisAlignment.end,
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
                          ),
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

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red[700],
        content: Container(
          height: 18,
          alignment: Alignment.center,
          child: Text(msg),
        ),
      ),
    );
  }

  void fileDownloaded(String path) {
    showModalBottomSheet(
      backgroundColor: AppTheme.mainBackgroud,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.0),
          topRight: Radius.circular(20.0),
        ),
      ),
      context: context,
      builder: (BuildContext context) {
        double _modalHeight = MediaQuery.of(context).size.height;
        double _modalWidth = MediaQuery.of(context).size.width;
        return Container(
          padding: EdgeInsets.only(
            top: _modalHeight * 0.03,
            left: _isTablet ? _modalWidth * 0.3 : 0,
            right: _isTablet ? _modalWidth * 0.3 : 0,
          ),
          alignment: Alignment.center,
          height: _modalHeight * 0.25,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: _modalHeight * 0.022,
                    color: Colors.black,
                  ),
                  children: <TextSpan>[
                    TextSpan(text: 'Sensor log data downloaded on\n'),
                    TextSpan(
                      text: '/Download/${path.split('/').last}',
                      style: TextStyle(color: AppTheme.mainColor),
                    ),
                    TextSpan(text: '.\nDo you want to open the file?'),
                  ],
                ),
              ),
              Divider(
                color: AppTheme.mainBackgroud,
                height: _modalHeight * 0.05,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _isTablet ? _modalWidth * 0.18 : _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppTheme.mainColor, width: 1.5),
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'No',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: AppTheme.mainColor,
                          ),
                        ),
                      ),
                    ),
                    onTap: () => Navigator.pop(context),
                  ),
                  InkWell(
                    splashColor: Colors.white.withOpacity(0.3),
                    child: Ink(
                      height: _modalHeight * 0.05,
                      width: _isTablet ? _modalWidth * 0.18 : _modalWidth * 0.35,
                      decoration: BoxDecoration(
                        color: AppTheme.mainColor,
                        borderRadius: BorderRadius.circular(50.0),
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          'Yes',
                          style: TextStyle(
                            fontSize: _modalHeight * 0.025,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    onTap: () async {
                      try {
                        Navigator.pop(context);
                        OpenResult res = await OpenFile.open(path);
                        if (res.type != ResultType.done) showError(res.message);
                      } catch (e) {
                        showError('Failed to open file!');
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

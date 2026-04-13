import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
import 'package:afri_commerce/models/order_model.dart';
import 'package:afri_commerce/providers/orders_provider.dart';

class OrderTrackingScreen extends StatefulWidget {
  final String orderId;

  const OrderTrackingScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  GoogleMapController? _mapController;
  Timer? _trackingTimer;

  static const LatLng _destinationLocation = LatLng(-1.3019, 36.7623);
  LatLng _riderLocation = const LatLng(-1.2921, 36.8219);
  bool _mapReady = false;

  final Map<String, String> _mockRider = const {
    'name': 'James Mwangi',
    'phone': '+254 700 123 456',
    'avatar': 'https://i.imgur.com/IXnwbLk.png',
  };

  @override
  void initState() {
    super.initState();
    _startTrackingSimulation();
  }

  @override
  void dispose() {
    _trackingTimer?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  void _startTrackingSimulation() {
    _trackingTimer?.cancel();
    _trackingTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted) return;

      final latDelta = _destinationLocation.latitude - _riderLocation.latitude;
      final lngDelta =
          _destinationLocation.longitude - _riderLocation.longitude;

      setState(() {
        _riderLocation = LatLng(
          _riderLocation.latitude + (latDelta * 0.08),
          _riderLocation.longitude + (lngDelta * 0.08),
        );
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLng(_riderLocation),
      );
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    if (mounted) {
      setState(() {
        _mapReady = true;
      });
    }
  }

  Set<Marker> _buildMarkers(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return {
      Marker(
        markerId: const MarkerId('rider'),
        position: _riderLocation,
        infoWindow: const InfoWindow(
          title: 'Rider',
          snippet: 'James is on the way',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          BitmapDescriptor.hueOrange,
        ),
      ),
      Marker(
        markerId: const MarkerId('destination'),
        position: _destinationLocation,
        infoWindow: const InfoWindow(
          title: 'Delivery point',
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          colorScheme.brightness == Brightness.dark
              ? BitmapDescriptor.hueAzure
              : BitmapDescriptor.hueGreen,
        ),
      ),
    };
  }

  Set<Polyline> _buildPolylines(BuildContext context) {
    return {
      Polyline(
        polylineId: const PolylineId('delivery_route'),
        color: Theme.of(context).colorScheme.primary,
        width: 5,
        points: [_riderLocation, _destinationLocation],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrdersProvider>(
      builder: (context, ordersProvider, _) {
        final order = ordersProvider.getOrderById(widget.orderId);

        if (order == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Order Tracking')),
            body: const Center(child: Text('Order not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Tracking - ${order.orderId}'),
            centerTitle: true,
          ),
          body: Stack(
            children: [
              // Map Section (50% of screen)
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: _buildMapSection(context, order),
              ),
              // Bottom Sheet (50% of screen with scrollable content)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: _buildBottomInfo(context, order),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMapSection(BuildContext context, OrderModel order) {
    return Stack(
      children: [
        GoogleMap(
          onMapCreated: _onMapCreated,
          initialCameraPosition: CameraPosition(
            target: _riderLocation,
            zoom: 13.8,
          ),
          markers: _buildMarkers(context),
          polylines: _buildPolylines(context),
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
        ),
        if (!_mapReady)
          Container(
            color: Theme.of(context).colorScheme.surface,
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
        Positioned(
          top: defaultPadding,
          right: defaultPadding,
          child: FloatingActionButton.small(
            heroTag: 'tracking_refresh',
            onPressed: () {
              _mapController?.animateCamera(
                CameraUpdate.newCameraPosition(
                  CameraPosition(target: _riderLocation, zoom: 14.5),
                ),
              );
            },
            child: const Icon(Icons.refresh),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomInfo(BuildContext context, OrderModel order) {
    return DraggableScrollableSheet(
      initialChildSize: 1.0,
      minChildSize: 0.5,
      maxChildSize: 1.0,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(defaultBorderRadious),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar for bottom sheet
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: defaultPadding),
                  // Rider Information
                  if (order.status == 'Shipped' ||
                      order.status == 'Processing') ...[
                    Text(
                      'Rider Information',
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: defaultPadding),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundImage: NetworkImage(_mockRider['avatar']!),
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _mockRider['name']!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text(
                                    '4.8 (245 trips)',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      debugPrint('Call ${_mockRider['phone']}');
                                    },
                                    icon: const Icon(Icons.phone),
                                    label: const Text('Call'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      debugPrint(
                                          'Chat with ${_mockRider['name']}');
                                    },
                                    icon: const Icon(Icons.chat),
                                    label: const Text('Chat'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: defaultPadding),
                    Divider(
                      color: Theme.of(context).dividerColor,
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(defaultPadding),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius:
                            BorderRadius.circular(defaultBorderRadious),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: defaultPadding / 2),
                          Expanded(
                            child: Text(
                              'Rider information will be available once order is shipped',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: defaultPadding),
                    Divider(
                      color: Theme.of(context).dividerColor,
                    ),
                  ],
                  const SizedBox(height: defaultPadding / 2),
                  // Tracking Details
                  Text(
                    'Delivery Estimate',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: defaultPadding),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Time',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '25 mins',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Distance',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '5.2 km',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Expected',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.outline,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '2:45 PM',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),
                  // Delivery Address
                  Text(
                    'Delivery Address',
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: defaultPadding / 2),
                      Expanded(
                        child: Text(
                          order.deliveryAddress.toString(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: defaultPadding),
                  // Back button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to Order'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

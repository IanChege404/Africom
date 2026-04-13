import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:afri_commerce/constants.dart';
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
  late GoogleMapController _mapController;

  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    // Simulate map loading
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() => _mapReady = true);
      }
    });
  }

  @override
  void dispose() {
    if (_mapReady) {
      _mapController.dispose();
    }
    super.dispose();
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

  Widget _buildMapSection(BuildContext context, dynamic order) {
    // Check if Google Maps is available (requires API key configuration)
    // For production, ensure Google Maps API key is configured in:
    // - Android: AndroidManifest.xml
    // - iOS: Info.plist

    return Stack(
      children: [
        // TODO: Replace with real Google Maps once API key is configured
        // For now, showing a static map fallback
        _buildStaticMapFallback(context, order),
        // Loading state while map initializes
        if (!_mapReady)
          Container(
            color: Colors.grey[200],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildStaticMapFallback(BuildContext context, dynamic order) {
    // Using a static map image from a static map service
    // This shows the delivery route visually
    return Container(
      color: Colors.grey[100],
      child: Stack(
        children: [
          // Static map image (from Google Static Maps API)
          Image.network(
            'https://maps.googleapis.com/maps/api/staticmap'
            '?center=-1.2921,36.8219'
            '&zoom=13'
            '&size=600x400'
            '&markers=color:red%7C-1.2921,36.8219'
            '&markers=color:green%7C-1.3019,36.7623'
            '&path=color:0x0000ff80%7Cweight:2%7C-1.2921,36.8219%7C-1.3019,36.7623'
            '&style=feature:all%7Celement:labels%7Cvisibility:off'
            '&key=AIzaSyA3gfYiEVx0sJGvCGdFJR6wFRAJbr5MFAY',
            // Note: This is a demo key, replace with your actual API key
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildMapPlaceholder(context);
            },
          ),
          // Rider annotation
          Positioned(
            left: MediaQuery.of(context).size.width * 0.4,
            top: MediaQuery.of(context).size.height * 0.2,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        spreadRadius: 2,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.two_wheeler,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Rider',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          // Destination annotation
          Positioned(
            right: MediaQuery.of(context).size.width * 0.2,
            bottom: MediaQuery.of(context).size.height * 0.05,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        spreadRadius: 2,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Delivery',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder(BuildContext context) {
    return Container(
      color: Colors.grey[100],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.map,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: defaultPadding),
          Text(
            'Map unavailable',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Check details below',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomInfo(BuildContext context, dynamic order) {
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
                  if (order.rider != null) ...[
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
                          backgroundImage: NetworkImage(order.rider['avatar']),
                        ),
                        const SizedBox(width: defaultPadding),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                order.rider['name'],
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
                                      // TODO: Implement call functionality
                                      debugPrint(
                                          'Call ${order.rider['phone']}');
                                    },
                                    icon: const Icon(Icons.phone),
                                    label: const Text('Call'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      // TODO: Implement chat functionality
                                      debugPrint(
                                          'Chat with ${order.rider['name']}');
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
                          order.shippingAddress,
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

// TODO: To enable real Google Maps, ensure:
// 1. Android: Add API key to AndroidManifest.xml
//    <meta-data
//      android:name="com.google.android.geo.API_KEY"
//      android:value="YOUR_API_KEY" />
//
// 2. iOS: Add API key to Info.plist
//    <key>GMSApiKey</key>
//    <string>YOUR_API_KEY</string>
//
// 3. Replace _buildMapSection to use actual GoogleMap widget:
//    GoogleMap(
//      onMapCreated: _onMapCreated,
//      initialCameraPosition: CameraPosition(
//        target: _riderLocation,
//        zoom: 15,
//      ),
//      markers: {
//        Marker(markerId: MarkerId('rider'), position: _riderLocation),
//        Marker(markerId: MarkerId('delivery'), position: _deliveryLocation),
//      },
//      polylines: {
//        Polyline(
//          polylineId: PolylineId('route'),
//          points: [_riderLocation, _deliveryLocation],
//          color: Colors.blue,
//        ),
//      },
//    )

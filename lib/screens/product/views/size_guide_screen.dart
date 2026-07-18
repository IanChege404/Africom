import 'package:flutter/material.dart';
import 'package:afri_commerce/constants.dart';

class SizeGuideScreen extends StatefulWidget {
  const SizeGuideScreen({super.key});

  @override
  State<SizeGuideScreen> createState() => _SizeGuideScreenState();
}

class _SizeGuideScreenState extends State<SizeGuideScreen> {
  bool _isShowCentimetersSize = false;

  void updateSizes() {
    setState(() {
      _isShowCentimetersSize = !_isShowCentimetersSize;
    });
  }

  @override
  Widget build(BuildContext context) {
    const sizeChart = {
      'XS': {'chest': '32-34', 'waist': '24-26', 'hip': '34-36'},
      'S': {'chest': '34-36', 'waist': '26-28', 'hip': '36-38'},
      'M': {'chest': '36-38', 'waist': '28-30', 'hip': '38-40'},
      'L': {'chest': '38-40', 'waist': '30-32', 'hip': '40-42'},
      'XL': {'chest': '40-42', 'waist': '32-34', 'hip': '42-44'},
    };

    const sizeChartCm = {
      'XS': {'chest': '81-86', 'waist': '61-66', 'hip': '86-91'},
      'S': {'chest': '86-91', 'waist': '66-71', 'hip': '91-97'},
      'M': {'chest': '91-97', 'waist': '71-76', 'hip': '97-102'},
      'L': {'chest': '97-102', 'waist': '76-81', 'hip': '102-107'},
      'XL': {'chest': '102-107', 'waist': '81-86', 'hip': '107-112'},
    };

    final displayChart = _isShowCentimetersSize ? sizeChartCm : sizeChart;
    final unit = _isShowCentimetersSize ? 'cm' : 'in';

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Size Guide'),
          centerTitle: true,
          automaticallyImplyLeading: false,
          actions: [
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Measurements in $unit',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Inches'),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Centimeters'),
                      ),
                    ],
                    selected: <bool>{_isShowCentimetersSize},
                    onSelectionChanged: (Set<bool> newSelection) {
                      updateSizes();
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: defaultPadding,
                  vertical: defaultPadding / 2,
                ),
                child: Table(
                  border: TableBorder.all(
                    color: Theme.of(context).colorScheme.outline,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  columnWidths: const {
                    0: FlexColumnWidth(1),
                    1: FlexColumnWidth(2),
                    2: FlexColumnWidth(2),
                    3: FlexColumnWidth(2),
                  },
                  children: [
                    // Header row
                    TableRow(
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                      ),
                      children: [
                        _buildTableCell(
                          'Size',
                          Theme.of(context).colorScheme.onPrimary,
                          isHeader: true,
                        ),
                        _buildTableCell(
                          'Chest',
                          Theme.of(context).colorScheme.onPrimary,
                          isHeader: true,
                        ),
                        _buildTableCell(
                          'Waist',
                          Theme.of(context).colorScheme.onPrimary,
                          isHeader: true,
                        ),
                        _buildTableCell(
                          'Hip',
                          Theme.of(context).colorScheme.onPrimary,
                          isHeader: true,
                        ),
                      ],
                    ),
                    // Data rows
                    ...displayChart.entries.map((entry) {
                      return TableRow(
                        children: [
                          _buildTableCell(entry.key, null),
                          _buildTableCell(entry.value['chest']!, null),
                          _buildTableCell(entry.value['waist']!, null),
                          _buildTableCell(entry.value['hip']!, null),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(defaultPadding),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableCell(
    String text,
    Color? textColor, {
    bool isHeader = false,
  }) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Center(
        child: Text(
          text,
          style: (isHeader
                  ? Theme.of(context).textTheme.labelMedium
                  : Theme.of(context).textTheme.bodySmall)
              ?.copyWith(color: textColor),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

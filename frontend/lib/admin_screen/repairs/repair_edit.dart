import '../../models/material_model.dart';
import '../../models/variants_model.dart';
import '/admin_screen/repairs/repair_details.dart';
import 'package:flutter/material.dart';
import '../../models/API/api_service.dart';
import '../../models/repairs_model.dart';

class UpdateRepairPage extends StatefulWidget {
  final String repairId;

  const UpdateRepairPage({super.key, required this.repairId});

  @override
  State<UpdateRepairPage> createState() => _UpdateRepairPageState();
}

class _UpdateRepairPageState extends State<UpdateRepairPage> {
  final List<String> statusOptions = [
    'Pending',
    'Approved',
    'In Progress',
    'Checking',
    'Done',
    'Cancelled'
  ];

  Map<String, double> serviceCosts = {};
  bool isLoading = true;
  String? errorMessage;

  List<MaterialModel> materialsList = [];
  MaterialModel? selectedMaterial;

  List<ServiceModel> serviceList = [];
  ServiceModel? selectedService;

  List<VariantsModel> materialVariants = [];
  VariantsModel? selectedVariant;

  String? getSafeRepairStatus(String? current) {
    return statusOptions.contains(current) ? current : null;
  }

  late Future<Map<String, dynamic>> _futureRepairData;
  List<Map<String, dynamic>> services = [];
  List<Map<String, dynamic>> materials = [];
  double totalAmount = 0.0;

  String paymentStatus = 'Unpaid';
  String repairStatus = 'Pending';
  final TextEditingController remarksController = TextEditingController();

  bool _isLoading = true;
  bool isLoadingVariants = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _futureRepairData = _fetchRepairDetails().then((data) {
      setState(() {
        _isLoading = false;
      });
      return data;
    }).catchError((err) {
      setState(() {
        _isLoading = false;
        _error = err;
      });
      throw err;
    });
    loadMaterials();
    loadServices();
  }

  void loadMaterials() async {
    try {
      final data = await APIService.fetchMaterials();
      setState(() {
        materialsList = data;
      });
    } catch (e) {
      debugPrint('Error loading materials: $e');
    }
  }

  void loadServices() async {
    try {
      final services = await fetchServices();

      setState(() {
        serviceList = services;
        isLoading = false;
      });
    } catch (err) {
      debugPrint('Error loading services: $err');
    }
  }

  Future<Map<String, dynamic>> _fetchRepairDetails() async {
    final repairData = await fetchRepairData(widget.repairId);
    final details = repairData['details'];

    services =
        List<Map<String, dynamic>>.from(repairData['services'] ?? []).map((s) {
      return {
        'id': s['service_id'] ?? s['id'],
        'service': s['service'],
        'fee': s['fee'],
      };
    }).toList();

    materials = List<Map<String, dynamic>>.from(repairData['materials'] ?? []);
    paymentStatus = details['payment_status'];
    repairStatus = details['status'];
    remarksController.text = details['remarks'] ?? '';

    calculateTotal();

    return repairData;
  }

  void calculateTotal() {
    double servicesTotal = services.fold(0.0, (sum, s) {
      final fee = double.tryParse(s['fee'].toString().trim()) ?? 0.0;
      return sum + fee;
    });

    double materialsTotal = materials.fold(0.0, (sum, m) {
      final cost = double.tryParse(m['cost'].toString().trim()) ?? 0.0;
      return sum + cost;
    });

    setState(() {
      totalAmount = servicesTotal + materialsTotal;
    });
  }

  void removeService(int index) {
    setState(() {
      services.removeAt(index);
      calculateTotal();
    });
  }

  void removeMaterial(int index) {
    setState(() {
      materials.removeAt(index);
      calculateTotal();
    });
  }

  void addService(ServiceModel service) {
    if (selectedService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a Service.')),
      );
      return;
    }
    if (services.any((s) => s['service'] == service.service)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${service.service} is already added.')),
      );
      return;
    }
    setState(() {
      services.add({
        'id': service.id,
        'service': service.service,
        'fee': service.cost,
      });
      calculateTotal();
    });
  }

  void addMaterial(MaterialModel material) async {
    if (selectedMaterial == null || selectedVariant == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select both Material and Variant.')),
      );
      return;
    }

    final exists = materials.any((m) => m['material'] == material.material);

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${material.material} (${selectedVariant!.variant}) is already added.'),
        ),
      );
      return;
    }

    materials.add({
      'id': material.id,
      'material': material.material,
      'variant_id': selectedVariant!.id,
      'variant_name': selectedVariant!.variant,
      'cost': selectedVariant!.cost,
    });
    calculateTotal();
    setState(() {
      selectedMaterial = null;
      selectedVariant = null;
      materialVariants = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Update Repair'),
        backgroundColor: Colors.grey[400],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureRepairData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No data available'));
          }

          if (_isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: $_error',
                      style: const TextStyle(color: Colors.red)),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _error = null;
                        _futureRepairData = _fetchRepairDetails();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final details = data['details'];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Client: ${details['client']}',
                    style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 20),
                const Text('Add Service:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButtonFormField<ServiceModel>(
                  value: selectedService,
                  decoration: const InputDecoration(labelText: 'Service'),
                  items: serviceList.map((service) {
                    return DropdownMenuItem<ServiceModel>(
                      value: service,
                      child: Text(service.service),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedService = value;
                    });
                  },
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: selectedService == null
                        ? null
                        : () => addService(selectedService!),
                    child: const Text('Add Service'),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Services:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ...services.asMap().entries.map((entry) {
                  final index = entry.key;
                  final s = entry.value;
                  return ListTile(
                    title: Text(s['service'] ?? 'Unknown'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${s['fee'] ?? 0.0}'),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final repairId = int.tryParse(widget.repairId);
                            final serviceId = s['id'];
                            bool success =
                                await deleteRepairService(repairId, serviceId);
                            if (success) {
                              setState(() {
                                removeService(index);
                              });
                            }
                          },
                        )
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 10),
                const Text('Add Material:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                DropdownButtonFormField<MaterialModel>(
                  value: selectedMaterial,
                  decoration: const InputDecoration(labelText: 'Material'),
                  items: materialsList.map((material) {
                    return DropdownMenuItem<MaterialModel>(
                      value: material,
                      child: Text(material.material),
                    );
                  }).toList(),
                  onChanged: (value) async {
                    if (value != null && value != selectedMaterial) {}
                    setState(() {
                      selectedMaterial = value;
                      selectedVariant = null;
                      materialVariants = [];
                      isLoadingVariants = true;
                    });

                    if (value != null) {
                      try {
                        final variants =
                            await APIService.fetchVariantsByMaterialId(
                                value.id);
                        setState(() {
                          materialVariants = variants;
                          isLoadingVariants = false;
                        });
                      } catch (e) {
                        debugPrint('Failed to load variants: $e');
                        setState(() {
                          isLoadingVariants = false;
                        });
                      }
                    } else {
                      setState(() {
                        isLoadingVariants = false;
                      });
                    }
                  },
                ),
                if (isLoadingVariants)
                  const Center(child: CircularProgressIndicator())
                else if (materialVariants.isNotEmpty)
                  DropdownButtonFormField<VariantsModel>(
                    value: selectedVariant,
                    decoration: const InputDecoration(labelText: 'Variant'),
                    items: materialVariants.map((variant) {
                      return DropdownMenuItem<VariantsModel>(
                        value: variant,
                        child:
                            Text('${variant.variant} (${variant.variantType})'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedVariant = value;
                      });
                    },
                  )
                else if (selectedMaterial != null)
                  const Text(
                    'No variants available for the selected material',
                    style: TextStyle(color: Colors.red),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: selectedMaterial == null
                        ? null
                        : () => addMaterial(selectedMaterial!),
                    child: const Text('Add Material'),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Materials:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                ...materials.asMap().entries.map((entry) {
                  final index = entry.key;
                  final m = entry.value;
                  return ListTile(
                    title: Text(m['variant_type'] != null &&
                            m['variant_type'].toString().isNotEmpty
                        ? '${m['variant_name']} (${m['variant_type']})'
                        : '${m['variant_name']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${m['cost'] ?? 0.0}'),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final repairId = int.tryParse(widget.repairId);
                            final materialId = int.tryParse(m['id'].toString());
                            bool success = await deleteRepairMaterial(
                                repairId, materialId);
                            if (success) {
                              setState(() {
                                removeMaterial(index);
                              });
                            }
                          },
                        )
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Text('Total Payable Amount:  ${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('Remarks:'),
                TextField(
                  controller: remarksController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Enter remarks',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: paymentStatus,
                  items: ['Paid', 'Unpaid']
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => paymentStatus = value!),
                  decoration:
                      const InputDecoration(labelText: 'Payment Status'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: getSafeRepairStatus(repairStatus),
                  items: statusOptions
                      .map((status) => DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          ))
                      .toList(),
                  onChanged: (value) => setState(() => repairStatus = value!),
                  decoration: const InputDecoration(labelText: 'Repair Status'),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey),
                      child: const Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        List<ServiceItem> selectedServices = services
                            .where((s) => s['id'] != null && s['fee'] != null)
                            .map((s) {
                          return ServiceItem(
                            serviceId: s['id'],
                            fee: safeToDouble(s['fee']),
                          );
                        }).toList();

                        List<MaterialItem> selectedMaterials = materials
                            .where((m) =>
                                m['id'] != null && m['variant_id'] != null)
                            .map((m) {
                          return MaterialItem(
                            materialId: m['id'],
                            variantId: m['variant_id'],
                            cost: safeToDouble(m['cost']),
                          );
                        }).toList();

                        final result = await updateRepair(
                          repairId: int.parse(widget.repairId),
                          selectedServices: selectedServices,
                          selectedMaterials: selectedMaterials,
                          paymentStatus: paymentStatus,
                          repairStatus: repairStatus,
                          remarks: remarksController.text,
                        );

                        final success = result['success'];
                        final message = result['message'];

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(message)),
                        );

                        if (success) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  RepairDetailsPage(repairId: widget.repairId),
                            ),
                          );
                        }
                      },
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  double safeToDouble(dynamic value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

import 'package:flutter/material.dart';
import 'package:aruu_billing/res/colors.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:aruu_billing/models/state_obj.dart';
import 'package:aruu_billing/res/components/k_text.dart';
import 'package:aruu_billing/utils/sized_box.dart';
import 'package:aruu_billing/view_models/customer_provider.dart';

import '../res/components/buttons.dart';
import '../res/components/k_dropdown_menu.dart';
import '../res/components/k_text_field.dart';
import '../res/dropdown_list.dart';
import '../utils/input_formatters.dart';
import '../utils/text_formats.dart';
import '../utils/toast_messages.dart';
import '../view_models/billing_provider.dart';

class AddCustomerDialog extends StatefulWidget {

  AddCustomerDialog({super.key});

  @override
  State<AddCustomerDialog> createState() => _AddCustomerDialogState();
}

class _AddCustomerDialogState extends State<AddCustomerDialog> {
  final FocusNode nameFocusNode = FocusNode();
  final FocusNode cityFocusNode = FocusNode();
  final FocusNode stateFocusNode = FocusNode();
  final FocusNode pinFocusNode = FocusNode();
  final FocusNode dialogKeyboardFocus = FocusNode();
  final dcityFocusNode = FocusNode();
  final dstateFocusNode = FocusNode();
  final dpinFocusNode = FocusNode();
  final FocusNode saveCustomerFocusNode = FocusNode();



  final FocusNode doorFocusNode = FocusNode();

  final TextEditingController nameController = TextEditingController();

  final TextEditingController mobileController = TextEditingController();

  final List<TextEditingController> addressControllers = List.generate(
    3,
    (_) => TextEditingController(),
  );
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      nameFocusNode.requestFocus(); // ✅ auto focus
    });
  }

  @override
  void dispose() {
    nameFocusNode.dispose();
    nameController.dispose();
    mobileController.dispose();
    dialogKeyboardFocus.dispose();
    saveCustomerFocusNode.dispose();
    for (final c in addressControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _closeAndFocusProduct(BillingProvider provider) {
    Navigator.pop(context, true);
    Future.delayed(const Duration(milliseconds: 100), () {
      provider.dropdownFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CustomersProvider>(
        builder: (context, customerProvider, child) {
      if (customerProvider.addresses.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          customerProvider.addAddress();
        });
      }
      if (customerProvider.deliveryAddresses.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          customerProvider.addDeliveryAddress();
        });
      }
      return RawKeyboardListener(
        focusNode: dialogKeyboardFocus,
        autofocus: true, // 👈 very important
        onKey: (event) {
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.escape) {

            /// 🔴 ESC pressed → dialog close + product focus
            _closeAndFocusProduct(
              context.read<BillingProvider>(),
            );
          }
        },
        child: AlertDialog(
            backgroundColor: Color(0xffEEEFF2),
            titlePadding: EdgeInsets.zero,
            title: Container(
              alignment: Alignment.center,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                  // bottomLeft and bottomRight will be zero by default, so no radius
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  MyText(
                    text: 'Add Customer',
                    fontSize: TextFormat.responsiveFontSize(context, 20),
                    fontWeight: FontWeight.bold,
                    textAlign: TextAlign.center,
                    color: Colors.white,
                  ),
                  400.width,
                  IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.clear,
                        color: Colors.white,
                      ))
                ],
              ),
            ),
            content: Container(
              width: 755,
              alignment: Alignment.center,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      20.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  MyText(
                                    text: "Customer Name",
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  MyText(
                                      text: "*", color: Colors.red, fontSize: 20)
                                ],
                              ),
                              5.height,
                              MyTextField(
                                hintText: "Enter Customer Name",
                                autofocus: true,
                                focusNode: nameFocusNode,
                                width: 250,
                                textCapitalization: TextCapitalization.words,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                isOptional: true,
                                labelText: '',
                                focusedBorderColor: AppColors.primary,
                                enabledBorderColor: Colors.grey.shade300,
                                fillColor: Color(0xffffffff),
                                borderRadius: 3,
                                onChanged: (value) {
                                  if (value.isNotEmpty) {
                                    String newValue = value[0].toUpperCase() + value.substring(1);
                                    if (newValue != value) {
                                      customerProvider.customerName.value = customerProvider.customerName.value.copyWith(
                                        text: newValue,
                                        selection: TextSelection.collapsed(
                                            offset: newValue.length),
                                      );
                                    }
                                  }
                                },
                                controller: customerProvider.customerName,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  MyText(
                                    text: "Customer Mobile No",
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  MyText(
                                      text: "*", color: Colors.red, fontSize: 20)
                                ],
                              ),
                              5.height,
                              MyTextField(
                                hintText: "Enter Mobile No",
                                autofocus: false,
                                width: 150,
                                controller: customerProvider.customerMobile,
                                textCapitalization: TextCapitalization.words,
                                keyboardType: TextInputType.number,
                                inputFormatters:
                                    InputFormatters.mobileNumberInput,
                                textInputAction: TextInputAction.next,
                                labelText: '',
                                isOptional: true,
                                focusedBorderColor: AppColors.primary,
                                enabledBorderColor: Colors.grey.shade300,
                                fillColor: Color(0xffffffff),
                                borderRadius: 3,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  MyText(
                                    text: "Company Name",
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  MyText(
                                      text: "*", color: Colors.red, fontSize: 20)
                                ],
                              ),
                              5.height,
                              MyTextField(
                                hintText: "Enter Company Name",
                                autofocus: false,
                                width: 250,
                                textCapitalization: TextCapitalization.words,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                                isOptional: true,
                                labelText: '',
                                focusedBorderColor: AppColors.primary,
                                enabledBorderColor: Colors.grey.shade300,
                                fillColor: Color(0xffffffff),
                                borderRadius: 3,
                                onChanged: (value) {
                                  if (value.isNotEmpty) {
                                    String newValue = value[0].toUpperCase() +
                                        value.substring(1);
                                    if (newValue != value) {
                                      customerProvider.companyName.value =
                                          customerProvider.companyName.value
                                              .copyWith(
                                            text: newValue,
                                            selection: TextSelection.collapsed(
                                                offset: newValue.length),
                                          );
                                    }
                                  }
                                },
                                controller: customerProvider.companyName,
                              ),
                            ],
                          ),
                        ],
                      ),
                      10.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              MyText(
                                text: "GST",
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              5.height,
                              MyTextField(
                                hintText: "Enter GST",
                                autofocus: false,
                                width: 350,
                                labelText: '',
                                isOptional: true,
                                focusedBorderColor: AppColors.primary,
                                enabledBorderColor: Colors.grey.shade300,
                                fillColor: Color(0xffffffff),
                                borderRadius: 3,
                                controller: customerProvider.customerGST,
                                inputFormatters: InputFormatters.gstInputFormat,
                                textCapitalization: TextCapitalization.characters,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              MyText(
                                text: "GST Location",
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              5.height,
                              MyTextField(
                                hintText: "Enter GST Location",
                                autofocus: false,
                                width: 350,
                                labelText: '',
                                isOptional: true,
                                focusedBorderColor: AppColors.primary,
                                enabledBorderColor: Colors.grey.shade300,
                                fillColor: Color(0xffffffff),
                                borderRadius: 3,
                                controller: customerProvider.customerGSTLocation,
                                textCapitalization: TextCapitalization.words,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),
                            ],
                          ),
                        ],
                      ),
                      10.height,
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: customerProvider.addresses.length,
                        itemBuilder: (context, index) {
                          final entry = customerProvider.addresses[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.home_filled),
                                      5.width,
                                      MyText(
                                        text: "Customer Address",
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ],
                                  ),
                                  //Text('Address ${index + 1}', style: TextStyle(fontWeight: FontWeight.bold)),
                                  10.height,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: "Door No/Street",
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Door No/Street",

                                            autofocus: false,
                                            width: 350,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 3,
                                            controller: entry.doorController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: "Area",
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Area",
                                            autofocus: false,
                                            width: 350,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: const Color(0xffffffff),
                                            borderRadius: 5,
                                            controller: entry.areaController,
                                            textCapitalization: TextCapitalization
                                                .sentences, // optional safeguard
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,

                                            // 🔹 First letter capital logic
                                            onChanged: (value) {
                                              if (value.isNotEmpty) {
                                                String newValue =
                                                    value[0].toUpperCase() +
                                                        value.substring(1);
                                                if (newValue != value) {
                                                  entry.areaController.value =
                                                      entry.areaController.value
                                                          .copyWith(
                                                    text: newValue,
                                                    selection:
                                                        TextSelection.collapsed(
                                                            offset:
                                                                newValue.length),
                                                  );
                                                }
                                              }
                                            },
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                  7.height,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "City",
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter City",
                                            focusNode: cityFocusNode,

                                            autofocus: false,
                                            width: 200,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 3,
                                            controller: entry.cityController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                            onFieldSubmitted: (value) {
                                              FocusScope.of(context).requestFocus(stateFocusNode);
                                            },
                                            inputFormatters: [
                                              TextInputFormatter.withFunction((oldValue, newValue) {
                                                if (newValue.text.isEmpty) return newValue;
                                                return newValue.copyWith(
                                                  text: newValue.text[0].toUpperCase() +
                                                      newValue.text.substring(1),
                                                  selection: newValue.selection,
                                                );
                                              }),
                                            ],

                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "State",
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          5.height,
                                          SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.13,
                                            child: MyDropdownMenu<StateObj>(
                                              key: ValueKey(entry.selectedState),
                                              focusNode: stateFocusNode,
                                              width: 280,
                                              enableSearch: true,
                                              enableFilter: true,
                                              requestFocusOnTap: true,
                                              menuHeight: 350,
                                              inputFormatters:
                                                  InputFormatters.textOnlyInput,
                                              initialSelection:
                                                  entry.selectedState,
                                              controller: entry.stateController,
                                              dropdownMenuEntries: listConstant
                                                  .statesOfIndia
                                                  .map((state) {
                                                return MyDropdownMenuEntry<
                                                    StateObj>(
                                                  value: state,
                                                  enabled: true,
                                                  label: state.name,
                                                );
                                              }).toList(),
                                              menuStyle: MenuStyle(
                                                backgroundColor:
                                                    WidgetStatePropertyAll(
                                                        AppColors.white),
                                              ),
                                              hintText: "Enter State",
                                              onSelected:
                                                  (StateObj? selectedState) {
                                                entry.selectedState =
                                                    selectedState;
                                                entry.stateController.text =
                                                    selectedState?.name ?? "";
                                                Future.delayed(const Duration(milliseconds: 100), () {
                                                  FocusScope.of(context).requestFocus(pinFocusNode);
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "Pincode",
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Pincode",
                                            focusNode:pinFocusNode ,
                                            autofocus: false,
                                            width: 200,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 5,
                                            inputFormatters:
                                                InputFormatters.pinCodeInput,
                                            controller: entry.pinController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                              onFieldSubmitted: (value) {
                                                FocusScope.of(context).requestFocus(doorFocusNode);
                                              }
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  7.height,
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () {
                                          if (entry.cityController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter city",
                                                color: Colors.red);
                                          } else if (entry
                                              .stateController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter state",
                                                color: Colors.red);
                                          } else if (entry
                                              .pinController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter pincode",
                                                color: Colors.red);
                                          } else if (entry
                                                  .pinController.text.length !=
                                              6) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text:
                                                    "Pincode must be 6 characters.",
                                                color: Colors.red);
                                          } else {
                                            customerProvider.addAddress();
                                          }
                                        },
                                        icon: const Icon(Icons.add,
                                            color: Color(0xff00B669)),
                                        label: const MyText(
                                            text: "Add Address",
                                            color: Color(0xff00B669)),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () {
                                          if (customerProvider.addresses.length ==
                                              1) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text:
                                                    "At least one address required",
                                                color: AppColors.errorMessage);
                                          } else {
                                            entry.selectedState = null;
                                            entry.stateController.text = "";
                                            customerProvider.removeAddress(index);
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      10.height,
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: customerProvider.deliveryAddresses.length,
                        itemBuilder: (context, index) {
                          final entry = customerProvider.deliveryAddresses[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.local_shipping_outlined),
                                      5.width,
                                      MyText(
                                        text: "Delivery Address",
                                        color: Colors.black,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ],
                                  ),
                                  //Text('Address ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  10.height,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: "Door No/Street",
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Door No/Street",
                                            focusNode: doorFocusNode,
                                            autofocus: false,
                                            width: 350,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 3,
                                            controller: entry.doorController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                          ),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          MyText(
                                            text: "Area",
                                            color: Colors.black,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Area",
                                            autofocus: false,
                                            width: 350,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 5,
                                            controller: entry.areaController,
                                            textCapitalization:
                                                TextCapitalization.sentences,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                            onChanged: (value) {
                                              if (value.isNotEmpty) {
                                                String newValue =
                                                    value[0].toUpperCase() +
                                                        value.substring(1);
                                                if (newValue != value) {
                                                  entry.areaController.value =
                                                      entry.areaController.value
                                                          .copyWith(
                                                    text: newValue,
                                                    selection:
                                                        TextSelection.collapsed(
                                                            offset:
                                                                newValue.length),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  10.height,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "City",
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter City",
                                            focusNode: dcityFocusNode,
                                            /// ✅ City → Enter → State
                                            onFieldSubmitted: (_) {
                                              FocusScope.of(context).requestFocus(dstateFocusNode);
                                            },

                                            autofocus: false,
                                            width: 200,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: const Color(0xffffffff),
                                            borderRadius: 3,
                                            controller: entry.cityController,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,

                                            // 🔹 Capitalize each word's first letter
                                            onChanged: (value) {
                                              if (value.isNotEmpty) {
                                                // split words and capitalize each
                                                String newValue =
                                                    value.split(' ').map((word) {
                                                  if (word.isEmpty) return '';
                                                  return word[0].toUpperCase() +
                                                      word.substring(1);
                                                }).join(' ');

                                                if (newValue != value) {
                                                  entry.cityController.value =
                                                      entry.cityController.value
                                                          .copyWith(
                                                    text: newValue,
                                                    selection:
                                                        TextSelection.collapsed(
                                                            offset:
                                                                newValue.length),
                                                  );
                                                }
                                              }
                                            },
                                          )
                                        ],
                                      ),
                                      10.width,
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "State",
                                                color: Colors.black,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          // SizedBox(
                                          //   width: MediaQuery.of(context)
                                          //           .size
                                          //           .width *
                                          //       0.13,
                                          //   child: MyDropdownMenu<StateObj>(
                                          //     key: ValueKey(entry.selectedState),
                                          //     width: 280,
                                          //     enableSearch: true,
                                          //     enableFilter: true,
                                          //     menuHeight: 350,
                                          //     controller: entry.stateController,
                                          //     inputFormatters:
                                          //         InputFormatters.textOnlyInput,
                                          //     initialSelection:
                                          //         entry.selectedState,
                                          //     dropdownMenuEntries: listConstant
                                          //         .statesOfIndia
                                          //         .map((state) {
                                          //       return MyDropdownMenuEntry<
                                          //           StateObj>(
                                          //         value: state,
                                          //         enabled: true,
                                          //         label: state.name,
                                          //       );
                                          //     }).toList(),
                                          //     menuStyle: MenuStyle(
                                          //       backgroundColor:
                                          //           WidgetStatePropertyAll(
                                          //               Colors.white),
                                          //     ),
                                          //     hintText: "Enter State",
                                          //     onSelected:
                                          //         (StateObj? selectedState) {
                                          //       entry.selectedState =
                                          //           selectedState;
                                          //       entry.stateController.text =
                                          //           selectedState?.name ?? "";
                                          //     },
                                          //   ),
                                          // ),
                                          SizedBox(
                                            width: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.13,
                                            child: MyDropdownMenu<StateObj>(
                                              key: ValueKey(entry.selectedState),
                                              focusNode: dstateFocusNode,
                                              width: 280,
                                              enableSearch: true,
                                              enableFilter: true,
                                              requestFocusOnTap: true,
                                              menuHeight: 350,
                                              inputFormatters:
                                              InputFormatters.textOnlyInput,
                                              initialSelection:
                                              entry.selectedState,
                                              controller: entry.stateController,
                                              dropdownMenuEntries: listConstant
                                                  .statesOfIndia
                                                  .map((state) {
                                                return MyDropdownMenuEntry<
                                                    StateObj>(
                                                  value: state,
                                                  enabled: true,
                                                  label: state.name,
                                                );
                                              }).toList(),
                                              menuStyle: MenuStyle(
                                                backgroundColor:
                                                WidgetStatePropertyAll(
                                                    AppColors.white),
                                              ),
                                              hintText: "Enter State",
                                              onSelected:
                                                  (StateObj? selectedState) {
                                                entry.selectedState =
                                                    selectedState;
                                                entry.stateController.text =
                                                    selectedState?.name ?? "";
                                                Future.delayed(const Duration(milliseconds: 100), () {
                                                  FocusScope.of(context).requestFocus(dpinFocusNode);
                                                });
                                              },
                                            ),
                                          )
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              MyText(
                                                text: "Pincode",
                                                color: Colors.black,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                              MyText(
                                                  text: "*",
                                                  color: Colors.red,
                                                  fontSize: 20)
                                            ],
                                          ),
                                          5.height,
                                          MyTextField(
                                            hintText: "Enter Pincode",
                                            autofocus: false,
                                            focusNode: dpinFocusNode,
                                            width: 200,
                                            labelText: '',
                                            isOptional: true,
                                            focusedBorderColor: AppColors.primary,
                                            enabledBorderColor:
                                                Colors.grey.shade300,
                                            fillColor: Color(0xffffffff),
                                            borderRadius: 5,
                                            controller: entry.pinController,
                                            inputFormatters:
                                                InputFormatters.pinCodeInput,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            keyboardType: TextInputType.text,
                                            textInputAction: TextInputAction.next,
                                          onEditingComplete:(){
                                            if (customerProvider.customerName.text.isEmpty) {
                                              customerProvider.loadingButtonController.reset();
                                              Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter customer name",
                                                color: Colors.red,
                                              );
                                              return;
                                            }
                                            if (customerProvider.customerMobile.text.isEmpty) {
                                              customerProvider.loadingButtonController.reset();
                                              Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter customer mobile no.",
                                                color: Colors.red,
                                              );
                                              return;
                                            }
                                            if (customerProvider.customerMobile.text.length !=
                                                10) {
                                              customerProvider.loadingButtonController.reset();
                                              Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter 10 digits mobile number",
                                                color: Colors.red,
                                              );
                                              return;
                                            }
                                            for (int i = 0;
                                            i < customerProvider.addresses.length;
                                            i++) {
                                              final address = customerProvider.addresses[i];
                                              if (address.cityController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter customer address city (Address ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (address.stateController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter customer address state (Address ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (address.pinController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter customer address pincode (Address ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (address.pinController.text.length != 6) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Pincode must be 6 characters. (Address ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                            }

                                            for (int i = 0;
                                            i < customerProvider.deliveryAddresses.length;
                                            i++) {
                                              final delivery =
                                              customerProvider.deliveryAddresses[i];
                                              if (delivery.cityController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter delivery address city (Delivery ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (delivery.stateController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter delivery address state (Delivery ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (delivery.pinController.text.isEmpty) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text:
                                                  "Please enter delivery address pincode (Delivery ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController
                                                    .reset();
                                                return;
                                              }
                                              if (delivery.pinController.text.length != 6) {
                                                Toasts.showToastBar(
                                                  context: context,
                                                  text: "Pincode must be 6 characters. (Delivery ${i + 1})",
                                                  color: Colors.red,
                                                );
                                                customerProvider.loadingButtonController.reset();
                                                return;
                                              }
                                            }
                                            customerProvider.addCustomer(
                                              context: context,
                                              name: customerProvider.customerName.text,
                                              mobile: customerProvider.customerMobile.text,
                                              gst: customerProvider.customerGST.text,
                                              gstLocation:
                                              customerProvider.customerGSTLocation.text,
                                            );
                                            // ✅ Customer save aana apram dropdown focus
                                            final billingProvider =
                                            Provider.of<BillingProvider>(context, listen: false);

                                            Future.delayed(const Duration(milliseconds: 100), () {
                                              billingProvider.dropdownFocusNode.requestFocus();
                                            });
                                            // ✅ After saving, focus product dropdown
                                          },

                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      TextButton.icon(
                                        onPressed: () {
                                          if (entry.cityController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter city",
                                                color: Colors.red);
                                          } else if (entry
                                              .stateController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter state",
                                                color: Colors.red);
                                          } else if (entry
                                              .pinController.text.isEmpty) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text: "Please enter pincode",
                                                color: Colors.red);
                                          } else if (entry
                                                  .pinController.text.length !=
                                              6) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text:
                                                    "Pincode must be 6 characters.",
                                                color: Colors.red);
                                          } else {
                                            customerProvider.addDeliveryAddress();
                                          }
                                        },
                                        icon: const Icon(Icons.add,
                                            color: Color(0xff00B669)),
                                        label: const MyText(
                                            text: "Add Address",
                                            color: Color(0xff00B669)),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete,
                                            color: Colors.red),
                                        onPressed: () {
                                          if (customerProvider
                                                  .deliveryAddresses.length ==
                                              1) {
                                            Toasts.showToastBar(
                                                context: context,
                                                text:
                                                    "At least one address required",
                                                color: AppColors.errorMessage);
                                          } else {
                                            entry.selectedState = null;
                                            entry.stateController.text = "";
                                            customerProvider
                                                .removeDeliveryAddress(index);
                                          }
                                        },
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      20.height,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              customerProvider.customerName.clear();
                              customerProvider.customerMobile.clear();
                              customerProvider.customerStreet.clear();
                              customerProvider.companyName.clear();
                              customerProvider.customerArea.clear();
                              customerProvider.customerCity.clear();
                              customerProvider.customerPincode.clear();
                              customerProvider.customerGST.clear();
                              customerProvider.customerGSTLocation.clear();
                              customerProvider.keepFirstAddressClearRest();
                              customerProvider.keepFirstDeliveryClearRest();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Color(0xffEEEFF2), // button background color
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(8), // rounded corners
                              ),
                              elevation: 0, // shadow
                            ),
                            child: const Text(
                              "Clear",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          20.height,
                          Buttons.loginButton(
                            context: context,
                            width: 160,
                            height: 30,
                            // loadingButtonController: loadingButtonController,
                            onPressed: () {
                              if (customerProvider.customerName.text.isEmpty) {
                                customerProvider.loadingButtonController.reset();
                                Toasts.showToastBar(
                                  context: context,
                                  text: "Please enter customer name",
                                  color: Colors.red,
                                );
                                return;
                              }
                              if (customerProvider.customerMobile.text.isEmpty) {
                                customerProvider.loadingButtonController.reset();
                                Toasts.showToastBar(
                                  context: context,
                                  text: "Please enter customer mobile no.",
                                  color: Colors.red,
                                );
                                return;
                              }
                              if (customerProvider.customerMobile.text.length !=
                                  10) {
                                customerProvider.loadingButtonController.reset();
                                Toasts.showToastBar(
                                  context: context,
                                  text: "Please enter 10 digits mobile number",
                                  color: Colors.red,
                                );
                                return;
                              }
                              for (int i = 0;
                                  i < customerProvider.addresses.length;
                                  i++) {
                                final address = customerProvider.addresses[i];
                                if (address.cityController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter customer address city (Address ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (address.stateController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter customer address state (Address ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (address.pinController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter customer address pincode (Address ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (address.pinController.text.length != 6) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Pincode must be 6 characters. (Address ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                              }

                              for (int i = 0;
                                  i < customerProvider.deliveryAddresses.length;
                                  i++) {
                                final delivery =
                                    customerProvider.deliveryAddresses[i];
                                if (delivery.cityController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter delivery address city (Delivery ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (delivery.stateController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter delivery address state (Delivery ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (delivery.pinController.text.isEmpty) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text:
                                        "Please enter delivery address pincode (Delivery ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController
                                      .reset();
                                  return;
                                }
                                if (delivery.pinController.text.length != 6) {
                                  Toasts.showToastBar(
                                    context: context,
                                    text: "Pincode must be 6 characters. (Delivery ${i + 1})",
                                    color: Colors.red,
                                  );
                                  customerProvider.loadingButtonController.reset();
                                  return;
                                }
                              }
                                customerProvider.addCustomer(
                                  context: context,
                                  name: customerProvider.customerName.text,
                                  mobile: customerProvider.customerMobile.text,
                                  gst: customerProvider.customerGST.text,
                                  gstLocation:
                                      customerProvider.customerGSTLocation.text,
                                );
                              // ✅ Customer save aana apram dropdown focus
                              final billingProvider =
                              Provider.of<BillingProvider>(context, listen: false);

                              Future.delayed(const Duration(milliseconds: 100), () {
                                billingProvider.dropdownFocusNode.requestFocus();
                              });
                                // ✅ After saving, focus product dropdown
                              },
                            text: 'Save Customer',
                            loadingButtonController:
                                customerProvider.loadingButtonController,
                          ),
                        ],
                      ),
                      // ElevatedButton(
                      //   onPressed: () {
                      //     //customerProvider.verifyGstNumber(customerProvider.customerGST.text);
                      //     // Example submission
                      //     print('Name: ${nameController.text}');
                      //     print('Mobile: ${mobileController.text}');
                      //     for (int i = 0; i < addressControllers.length; i++) {
                      //       print('Address ${i + 1}: ${addressControllers[i].text}');
                      //     }
                      //     Navigator.pop(context);
                      //   },
                      //   child: Text('Submit'),
                      // ),
                    ],
                  ),
                ),
              ),
            )),
      );
    });
  }
}

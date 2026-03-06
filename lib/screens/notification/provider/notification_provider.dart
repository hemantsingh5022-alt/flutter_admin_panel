import '../../../core/data/data_provider.dart';
import '../../../models/notification_result.dart';
import 'package:flutter/cupertino.dart';
import '../../../services/http_services.dart';
import '../../../models/api_response.dart';
import '../../../utility/snack_bar_helper.dart';
import '../../../utility/constants.dart';
import '../../../models/my_notification.dart';
class NotificationProvider extends ChangeNotifier {
  HttpService service = HttpService();
  final DataProvider _dataProvider;

  final sendNotificationFormKey = GlobalKey<FormState>();

  TextEditingController titleCtrl = TextEditingController();
  TextEditingController descriptionCtrl = TextEditingController();
  TextEditingController imageUrlCtrl = TextEditingController();

  NotificationResult? notificationResult;

  NotificationProvider(this._dataProvider);
  
  //TODO: should complete sendNotification
sendNotification() async {
  try {

    Map<String, dynamic> notification = {
      "title": titleCtrl.text.trim(),
      "description": descriptionCtrl.text.trim(),
      "imageUrl": imageUrlCtrl.text.trim(),
    };

    final response = await service.addItem(
      endpointUrl: 'notification/send-notification',
      itemData: notification,
    );

    if (response.isOk) {

      ApiResponse apiResponse =
          ApiResponse.fromJson(response.body, null);

      if (apiResponse.success == true) {
        clearFields();

        SnackBarHelper.showSuccessSnackBar(
            apiResponse.message ?? "Success");
        _dataProvider.getAllNotifications();    
      } else {
        SnackBarHelper.showSuccessSnackBar(
            apiResponse.message ?? "Failed");
      }

    } else {
      SnackBarHelper.showSuccessSnackBar(
          response.statusText ?? "Server Error");
    }

  } catch (e) {
    SnackBarHelper.showErrorSnackBar("Error: $e");
  }
}

  //TODO: should complete deleteNotification
Future<bool> deleteNotification(String notificationId, {bool showSnack = false}) async {
  try {
    final response = await service.deleteItem(
      endpointUrl: 'notification/delete-notification', // your backend delete route
      itemId: notificationId,
    );

    if (response.isOk) {
     
      if (showSnack) {
        SnackBarHelper.showSuccessSnackBar("Notification deleted successfully");
          _dataProvider.getAllNotifications();    
      }

      return true;
    } else {
      if (showSnack) {
        SnackBarHelper.showErrorSnackBar(
            "Failed to delete notification: ${response.body?['message'] ?? response.statusText}");
      }
      return false;
    }
  } catch (e) {
    if (showSnack) {
      SnackBarHelper.showErrorSnackBar("Error deleting notification: $e");
    }
    return false;
  }
}
  //TODO: should complete getNotificationInfo
/*
Future<MyNotification?> getNotificationInfo(String notificationId, {bool showSnack = false}) async {
  try {
    final response = await service.getItems(
      endpointUrl: 'notification/$notificationId', // backend route to get single notification
    );

    if (response.isOk) {
      final apiResponse = ApiResponse<MyNotification>.fromJson(
        response.body,
        (json) => MyNotification.fromJson(json),
      );

      if (showSnack) {
        SnackBarHelper.showSuccessSnackBar("Notification fetched successfully");
      }

      return apiResponse.data;
    } else {
      if (showSnack) {
        SnackBarHelper.showErrorSnackBar(
            "Failed to fetch notification: ${response.body?['message'] ?? response.statusText}");
      }
      return null;
    }
  } catch (e) {
    if (showSnack) {
      SnackBarHelper.showErrorSnackBar("Error fetching notification: $e");
    }
    return null;
  }
}
*/
  clearFields() {
    titleCtrl.clear();
    descriptionCtrl.clear();
    imageUrlCtrl.clear();
  }

  updateUI() {
    notifyListeners();
  }
}

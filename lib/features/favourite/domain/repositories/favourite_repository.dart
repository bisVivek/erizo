import 'package:get/get.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/favourite/domain/repositories/favourite_repository_interface.dart';
import 'package:sixam_mart/helper/module_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';

class FavouriteRepository implements FavouriteRepositoryInterface<ResponseModel> {
  final ApiClient apiClient;
  FavouriteRepository({required this.apiClient});

  Map<String, String>? _productHeaders() {
    return ModuleHelper.productModuleHeaders(apiClient.getHeader());
  }

  bool get _muteErrors => ModuleHelper.muteCartApiErrors();

  @override
  Future<Response> getList({int? offset}) async {
    final Map<String, String>? headers = _productHeaders();
    if (headers == null && _muteErrors) {
      return const Response(statusCode: 200, body: {'item': [], 'store': []});
    }
    return await apiClient.getData(
      AppConstants.wishListGetUri,
      headers: headers,
      handleError: !_muteErrors,
    );
  }

  @override
  Future<ResponseModel> add(dynamic a, {bool isStore = false, int? id}) async {
    ResponseModel responseModel;
    final Map<String, String>? headers = _productHeaders();
    if (headers == null) {
      return ResponseModel(false, 'sorry_something_went_wrong'.tr);
    }
    Response response = await apiClient.postData(
      '${AppConstants.addWishListUri}${isStore ? 'store_id=' : 'item_id='}$id',
      null,
      headers: headers,
      handleError: false,
    );
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  @override
  Future<ResponseModel> delete(int? id, {bool isStore = false}) async {
    ResponseModel responseModel;
    final Map<String, String>? headers = _productHeaders();
    if (headers == null) {
      return ResponseModel(false, 'sorry_something_went_wrong'.tr);
    }
    Response response = await apiClient.deleteData(
      '${AppConstants.removeWishListUri}${isStore ? 'store_id=' : 'item_id='}$id',
      headers: headers,
      handleError: false,
    );
    if (response.statusCode == 200) {
      responseModel = ResponseModel(true, response.body['message']);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    return responseModel;
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }

}
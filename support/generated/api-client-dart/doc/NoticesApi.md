# news_api_client.api.NoticesApi

## Load the API package
```dart
import 'package:news_api_client/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**notices**](NoticesApi.md#notices) | **GET** /api/v1/notices | 


# **notices**
> NoticeList notices(locale)



What the bell lists: breaking news, live coverage, new stories and the newsroom's own notices, of the last week. The same for everyone; which of them a reader has seen is kept on their device.

### Example
```dart
import 'package:news_api_client/api.dart';

final api = NewsApiClient().getNoticesApi();
final String locale = locale_example; // String | 

try {
    final response = api.notices(locale);
    print(response);
} on DioException catch (e) {
    print('Exception when calling NoticesApi->notices: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **locale** | **String**|  | [optional] 

### Return type

[**NoticeList**](NoticeList.md)

### Authorization

[readerBearer](../README.md#readerBearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)


class DeviceRegistrationResponse {
  final DeviceRegistrationId? device;
  final String? message;

  DeviceRegistrationResponse({this.device, this.message});

  factory DeviceRegistrationResponse.fromMap(Map<String, dynamic> map) {
    return DeviceRegistrationResponse(
      device: map['connectedDevice'] != null
          ? DeviceRegistrationId.fromMap(map['connectedDevice'])
          : null,
      message: map['message'] as String?,
    );
  }
}

class DeviceRegistrationId {
  final String? id;

  DeviceRegistrationId({this.id});

  factory DeviceRegistrationId.fromMap(Map<String, dynamic> map) {
    return DeviceRegistrationId(id: map['id'] as String?);
  }
}

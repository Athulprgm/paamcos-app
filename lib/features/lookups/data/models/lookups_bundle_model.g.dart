// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lookups_bundle_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LookupsBundleImpl _$$LookupsBundleImplFromJson(Map<String, dynamic> json) =>
    _$LookupsBundleImpl(
      branches: (json['branches'] as List<dynamic>?)
              ?.map((e) => BranchSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <BranchSummary>[],
      schemes: (json['schemes'] as List<dynamic>?)
              ?.map((e) =>
                  DepositSchemeSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <DepositSchemeSummary>[],
      ranks: (json['ranks'] as List<dynamic>?)
              ?.map((e) => AgentRankSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <AgentRankSummary>[],
    );

Map<String, dynamic> _$$LookupsBundleImplToJson(_$LookupsBundleImpl instance) =>
    <String, dynamic>{
      'branches': instance.branches.map((e) => e.toJson()).toList(),
      'schemes': instance.schemes.map((e) => e.toJson()).toList(),
      'ranks': instance.ranks.map((e) => e.toJson()).toList(),
    };

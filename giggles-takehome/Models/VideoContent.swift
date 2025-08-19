//
//  VideoContent.swift
//  giggles-takehome
//
//  Created by Robert Avellar on 8/15/25.
//

import Foundation

struct VideoResponse: Codable {
    let success: Bool
    let count: Int
    let videos: [VideoContent]
    let nextCursor: String
    let hasMore: Bool
}

struct VideoContent: Codable, Identifiable {
    let id: String
    let userID: String
    let media: String
    let hls: String?
    let isPhoto: Bool
    let allowComments: Bool
    let tokenSupply: Double
    let views: Int
    let postReportCounter: Int
    let createdAt: String
    let audioURL: String?
    let postDescription: String
    let videoThumbnail: String?
    let videoOptimized: String
    let hashtag: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case userID = "user_id"
        case media
        case hls
        case isPhoto = "is_photo"
        case allowComments = "allow_comments"
        case tokenSupply = "token_supply"
        case views
        case postReportCounter = "post_report_counter"
        case createdAt = "created_at"
        case audioURL = "audio_url"
        case postDescription = "post_description"
        case videoThumbnail = "video_thumbnail"
        case videoOptimized = "videooptimized"
        case hashtag
    }
    
    var thumbnailURL: String {
        if isPhoto {
            return media
        }
        return videoThumbnail ?? media
    }
    
    var videoURL: String {
        if let hls = hls, !hls.isEmpty, videoOptimized == "true" {
            return hls
        }
        return media
    }
    
    var isVideoOptimized: Bool {
        return videoOptimized == "true"
    }
}

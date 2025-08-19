//
//  ProfileViewModel.swift
//  giggles-takehome
//
//  Created by Robert Avellar on 8/15/25.
//

import Foundation

class ProfileViewModel {
    
    var onVideosUpdated: (([VideoContent]) -> Void)?
    private var videos: [VideoContent] = []
    
    func loadVideos() {
        // Load mock data for now - in production this would be an API call
        if let mockData = loadMockData() {
            self.videos = mockData.videos
            onVideosUpdated?(videos)
        }
    }
    
    // MARK: - Mock Data
    private func loadMockData() -> VideoResponse? {
        let mockJSON = """
        {
          "success": true,
          "count": 10,
          "videos": [
            {
              "id": "397ba5bb-c0d6-4cb4-b9ff-7a47855daa0a",
              "user_id": "6c87570d-bc14-4f11-9fab-6660b9feab2a",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1752272418178_0.jpg?alt=media&token=96041012-478b-412d-92bf-e63807370a6f",
              "hls": null,
              "is_photo": true,
              "allow_comments": true,
              "token_supply": 11976.464572234283,
              "views": 6315,
              "post_report_counter": 0,
              "created_at": "2025-07-11T22:20:59.438+00:00",
              "audio_url": null,
              "post_description": "aura farming 🛣️",
              "video_thumbnail": null,
              "videooptimized": "false",
              "hashtag": "#giggles"
            },
            {
              "id": "4a4244c1-5eea-46e6-8345-c7f39db0f824",
              "user_id": "6c87570d-bc14-4f11-9fab-6660b9feab2a",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1752306618199.mp4?alt=media&token=3823a458-9256-4f2c-a5e6-85b90b762237",
              "hls": "https://media.gigglescdn.com/users/BOhIyKxQvydzZXDYJOBpu2egweR2/uploads/nYZFZCdtsaO0RUPfeVcU/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 15953.647499735875,
              "views": 6536,
              "post_report_counter": 0,
              "created_at": "2025-07-12T07:50:44.161+00:00",
              "audio_url": null,
              "post_description": "how aura works 👍🏿",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1752306643123_thumbnail.png?alt=media&token=f77c4e0e-3718-417b-af60-25e6e34cf2e7",
              "videooptimized": "true",
              "hashtag": "#jesus"
            },
            {
              "id": "114f0c4a-2732-423b-9305-6eb8bd052fa1",
              "user_id": "51fa1df2-233d-4b5b-812b-a1b2c08dee78",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2F5yfsGphOPtSUq2z2eW9ebbdxIIF2%2Fuploads%2F1753688649682.mp4?alt=media&token=a57c39ce-fb24-4e30-afc7-0044616669cb",
              "hls": "https://media.gigglescdn.com/users/5yfsGphOPtSUq2z2eW9ebbdxIIF2/uploads/AYa9QGxfTuyPVrMvSjBI/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 4579.692709494452,
              "views": 3808,
              "post_report_counter": 0,
              "created_at": "2025-07-28T07:45:49.509+00:00",
              "audio_url": null,
              "post_description": "i broke out of jail to farm aura 😭😭🥀🥀",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1753688748020_thumbnail.png?alt=media&token=d0e4a0d9-4588-4abc-9140-a91ebcf5efb0",
              "videooptimized": "true",
              "hashtag": "#diddy"
            },
            {
              "id": "831b57cb-dcdc-4986-aef7-3363aa9ac825",
              "user_id": "6c87570d-bc14-4f11-9fab-6660b9feab2a",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1751168264104.mp4?alt=media&token=23602f70-5239-4596-9af7-3fdfe9a18952",
              "hls": "https://media.gigglescdn.com/users/BOhIyKxQvydzZXDYJOBpu2egweR2/uploads/Nbb6Qzarw8gtsAyOIQ4K/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 28433.120648516877,
              "views": 17552,
              "post_report_counter": 0,
              "created_at": "2025-06-29T03:37:48.34+00:00",
              "audio_url": null,
              "post_description": "",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751168267032_thumbnail.png?alt=media&token=58e9d374-2469-49df-91c0-e7856e7f2109",
              "videooptimized": "false",
              "hashtag": "#locked"
            },
            {
              "id": "346e3ac4-c68e-4a73-9bea-37db31adc626",
              "user_id": "6c87570d-bc14-4f11-9fab-6660b9feab2a",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1751168064311.mp4?alt=media&token=a1801b18-839f-44df-8d33-ff49ad5d1470",
              "hls": "https://media.gigglescdn.com/users/BOhIyKxQvydzZXDYJOBpu2egweR2/uploads/Hq7fOtPg5tKCmyU6SRde/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 7809.263911305865,
              "views": 10442,
              "post_report_counter": 1,
              "created_at": "2025-06-29T03:35:44.242+00:00",
              "audio_url": null,
              "post_description": "everyone knows someone",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751168142627_thumbnail.png?alt=media&token=d70daab9-99ce-4229-8002-9fd5378774bb",
              "videooptimized": "false",
              "hashtag": "#relatable"
            },
            {
              "id": "aa219cb8-232b-4dce-ad6f-68a532bc5f79",
              "user_id": "288f4156-5058-4428-b07b-f6db8985420d",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FtWPeNiClH1SYO02jTWicoj5S5tq1%2Fuploads%2F1751170574508569.mp4?alt=media&token=cbeff1fb-9d56-4e24-9f84-5460e741a29f",
              "hls": "https://media.gigglescdn.com/users/tWPeNiClH1SYO02jTWicoj5S5tq1/uploads/UfP8gxJW36sdtZrb4ty9/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 6439.598140556686,
              "views": 13640,
              "post_report_counter": 0,
              "created_at": "2025-06-29T04:16:38.492+00:00",
              "audio_url": null,
              "post_description": "lowkey just tryna piss twin🥀",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751170595668.png?alt=media&token=aef62870-6fdd-48c5-80eb-edf9766eb9b8",
              "videooptimized": "false",
              "hashtag": ""
            },
            {
              "id": "1c505f85-623c-49f4-a9f8-ffa72fce81d4",
              "user_id": "3354c59b-abba-4fce-a3e1-7e6638a70434",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1751168733705.mp4?alt=media&token=c8f96a2b-4219-4b91-b9d9-b347cd1bb69b",
              "hls": "https://media.gigglescdn.com/users/6j84zgh1gSOsd5WNJDoXPihSe8l2/uploads/Am3XAWNjA3vIqzmejfYu/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 17295.252610648975,
              "views": 21706,
              "post_report_counter": 0,
              "created_at": "2025-06-29T03:46:03.23+00:00",
              "audio_url": null,
              "post_description": "mythical reel pull 😭🙏",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751168761876_thumbnail.png?alt=media&token=a71067c6-f7c4-4da7-adf1-a47ab9eca219",
              "videooptimized": "false",
              "hashtag": "#reelpull"
            },
            {
              "id": "675638b3-ebc6-4bc2-a662-04731fc9d7e8",
              "user_id": "c1924a80-46d3-4441-9f6a-9aaf4ab52397",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2F9ajiOsmK0EUTej7AjfzoFCNeVsZ2%2Fuploads%2F1752070064293_0.jpg?alt=media&token=7dac9038-a15c-4ac2-a4f1-cdd25be825f8",
              "hls": null,
              "is_photo": true,
              "allow_comments": true,
              "token_supply": 469.07102852440437,
              "views": 2972,
              "post_report_counter": 0,
              "created_at": "2025-07-09T14:08:11.172+00:00",
              "audio_url": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/audio%2FFluffing%20a%20Duck.mp3?alt=media&token=3484477e-47e1-4990-a7fb-3c13bd885599",
              "post_description": "comment if you know  🥀",
              "video_thumbnail": null,
              "videooptimized": "false",
              "hashtag": "#aura"
            },
            {
              "id": "2d68033b-0b57-44bd-a487-aac403345bdd",
              "user_id": "ec6cbb7c-6623-415b-ad1a-8d6a635d186e",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1751170506788.mp4?alt=media&token=463522f7-84c0-44ca-8240-3e4896f1e1a7",
              "hls": "https://media.gigglescdn.com/users/SJCnKZZqGvST9dX4bz991vxqkSr1/uploads/pcXfUwRm3YWny12yaDp2/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 6233.458309072621,
              "views": 13320,
              "post_report_counter": 0,
              "created_at": "2025-06-29T04:15:49.891+00:00",
              "audio_url": null,
              "post_description": "Risky post",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751170548477_thumbnail.png?alt=media&token=e57f29f0-d75a-46c8-8117-add3bc843230",
              "videooptimized": "false",
              "hashtag": "#goon"
            },
            {
              "id": "5fc33977-aa4c-4829-8454-609d53987dcd",
              "user_id": "8cc1b9e7-2c00-4d07-aa34-e8672ab98b17",
              "media": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/users%2FBOhIyKxQvydzZXDYJOBpu2egweR2%2Fuploads%2F1751170659097.mp4?alt=media&token=b7649b56-4317-4ac1-b836-1ea7ff58bc03",
              "hls": "https://media.gigglescdn.com/users/qg1OZy6vKRRyHDqmSRNPdBNAFwF3/uploads/KOZEsQcKrv3d22A2wlFk/master.m3u8",
              "is_photo": false,
              "allow_comments": true,
              "token_supply": 4249.040250965615,
              "views": 9027,
              "post_report_counter": 0,
              "created_at": "2025-06-29T04:17:56.369+00:00",
              "audio_url": null,
              "post_description": "",
              "video_thumbnail": "https://firebasestorage.googleapis.com/v0/b/giggles-38f35.firebasestorage.app/o/thumbnails%2F1751170675081_thumbnail.png?alt=media&token=5d9501e2-6ab3-462b-aab1-51f361069095",
              "videooptimized": "false",
              "hashtag": "#Econ"
            }
          ],
          "nextCursor": "onboarding_complete",
          "hasMore": true
        }
        """
        
        guard let data = mockJSON.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(VideoResponse.self, from: data)
    }
}

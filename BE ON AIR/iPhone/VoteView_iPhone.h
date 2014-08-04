//
//  VoteView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 14.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import <AudioToolbox/AudioToolbox.h>
#import "CellVote.h"
#import "CustomHeader.h"
#import "VoteResultView_iPhone.h"
#import "LocalizationSystem.h"

@protocol VoteDelegate;
@interface VoteView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource, UITextViewDelegate, VoteResultDelegate>

{
    id <VoteDelegate> __unsafe_unretained delegate;
    NSArray *voteArray;
    IBOutlet UITableView *voteTable;
    IBOutlet CellVote *cellVote;
    
    IBOutlet UIView *footerView;
    IBOutlet UIButton *startButton;
    
    int votingID;
    BOOL anonymous;
    BOOL answerType;
    NSString *questionText;
    
    //NSMutableArray *voteResultsArray;
    
    VoteResultView_iPhone *voteResultView_iPhone;
    
    BOOL votingActive;
    int numberOfListenersCount;
    
    NSString *broadcastTitleString;

}

@property(nonatomic, unsafe_unretained) id <VoteDelegate> delegate;
@property (nonatomic) int numberOfListenersCount;
@property(nonatomic,retain)     NSString *broadcastTitleString;

- (IBAction) switchAction:(id)sender;
- (void) updateVotingResult:(NSDictionary *) newAnswer;
- (void) updateNumberOfListeners;
- (void) sendVotingResultData:(NSDictionary *) newVotingResultData;

@end
@protocol VoteDelegate <NSObject>
@optional
- (void)sendVotingData:(NSDictionary *) newVotingData;
- (void)sendVotingResult:(NSDictionary *) newVotingResult;

@end

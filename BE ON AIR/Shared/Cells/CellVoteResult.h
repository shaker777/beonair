//
//  CellVoteResult.h
//  Speakermate
//
//  Created by Alexander Troitsky on 29.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "LocalizationSystem.h"


@interface CellVoteResult : UITableViewCell
{
    IBOutlet UITextView *questionTextView;
    IBOutlet UILabel *totalVotedLabel;
    
    IBOutlet UILabel *yesLabel;
    IBOutlet UILabel *noLabel;
    IBOutlet UILabel *refrainLabel;
    
    IBOutlet UILabel *yesValueLabel;
    IBOutlet UILabel *noValueLabel;
    IBOutlet UILabel *refrainValueLabel;
    
    IBOutlet UIProgressView *yesProgressView;
    IBOutlet UIProgressView *noProgressView;
    IBOutlet UIProgressView *refrainProgressView;
    
}

-(void) setupProgressViews;
- (void) setQuestion:(NSString *)newQuestion;
- (void) setLabels;
- (void) setVotedCounter:(NSInteger) votedCount withTotalCount:(NSInteger) totalCount;
- (void) hideRefrainAnswers:(BOOL) hide;
- (void) setCounters:(NSInteger) yesCount withNoCount:(NSInteger) noCount withRefrainCount:(NSInteger) refrainCount withListenersCount:(NSInteger) listenersCount;

@end

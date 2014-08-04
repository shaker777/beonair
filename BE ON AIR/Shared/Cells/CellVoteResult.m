//
//  CellVoteResult.m
//  Speakermate
//
//  Created by Alexander Troitsky on 29.05.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "CellVoteResult.h"

@implementation CellVoteResult

-(void) setupProgressViews
{
    yesProgressView.progressImage = [[UIImage imageNamed:@"voting-progress-green.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    noProgressView.progressImage = [[UIImage imageNamed:@"voting-progress-red.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    refrainProgressView.progressImage = [[UIImage imageNamed:@"voting-progress-blue.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    
    yesProgressView.trackImage = [[UIImage imageNamed:@"voting-progress-white.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    noProgressView.trackImage = [[UIImage imageNamed:@"voting-progress-white.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    refrainProgressView.trackImage = [[UIImage imageNamed:@"voting-progress-white.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
}

- (void)setQuestion:(NSString *)newQuestion
{
    questionTextView.text = newQuestion;
    
    int questionTextHeight =0.0f;
    
    CGSize size = [newQuestion   sizeWithFont:[UIFont systemFontOfSize:16.0f] constrainedToSize:CGSizeMake(280, 5000) lineBreakMode:0];
    questionTextHeight = size.height+20;
    
    questionTextView.frame = CGRectMake(10,0,280,questionTextHeight);

    
}

- (void) setLabels
{
    yesLabel.text = SMLocalizedString(@"yea", nil);
    noLabel.text = SMLocalizedString(@"nay", nil);
    refrainLabel.text = SMLocalizedString(@"abstain", nil);
    
    yesLabel.frame = CGRectMake(5,questionTextView.frame.size.height,60,20);
    noLabel.frame = CGRectMake(5,questionTextView.frame.size.height+20,60,20);
    refrainLabel.frame = CGRectMake(5,questionTextView.frame.size.height+20+20,60,20);
    
    yesValueLabel.frame = CGRectMake(245,questionTextView.frame.size.height,30,20);
    noValueLabel.frame = CGRectMake(245,questionTextView.frame.size.height+20,30,20);
    refrainValueLabel.frame = CGRectMake(245,questionTextView.frame.size.height+20+20,30,20);
    
    yesProgressView.frame = CGRectMake(70,questionTextView.frame.size.height+6,170,10);
    noProgressView.frame = CGRectMake(70,questionTextView.frame.size.height+6+20,170,10);
    refrainProgressView.frame = CGRectMake(70,questionTextView.frame.size.height+6+20+20,170,10);
    
}

- (void) setVotedCounter:(NSInteger) votedCount withTotalCount:(NSInteger) totalCount
{
    NSString *totalVotedString = SMLocalizedString(@"Total voted", nil);
    totalVotedLabel.text = [NSString stringWithFormat:@"%@:%li/%i", totalVotedString, (long)votedCount, (int)totalCount];
}

- (void) hideRefrainAnswers:(BOOL) hide
{
    if (hide) {
        refrainLabel.hidden = NO;
        refrainValueLabel.hidden = NO;
        refrainProgressView.hidden = NO;
        
        totalVotedLabel.frame = CGRectMake(10, questionTextView.frame.size.height+65, 280, 20);
    }
    else
    {
        refrainLabel.hidden = YES;
        refrainValueLabel.hidden = YES;
        refrainProgressView.hidden = YES;
        
        totalVotedLabel.frame = CGRectMake(10, questionTextView.frame.size.height+65-20, 280, 20);
    }
}

- (void) setCounters:(NSInteger) yesCount withNoCount:(NSInteger) noCount withRefrainCount:(NSInteger) refrainCount withListenersCount:(NSInteger) listenersCount
{
    yesValueLabel.text = [NSString stringWithFormat:@"%i",(int)yesCount];
    noValueLabel.text = [NSString stringWithFormat:@"%i",(int)noCount];
    refrainValueLabel.text = [NSString stringWithFormat:@"%i",(int)refrainCount];
    
    [yesProgressView setProgress:(float) yesCount/listenersCount animated:NO];
    [noProgressView setProgress:(float) noCount/listenersCount animated:NO];
    [refrainProgressView setProgress:(float) refrainCount/listenersCount animated:NO];
}

@end










